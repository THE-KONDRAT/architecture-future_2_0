# Развёртывание инфраструктуры через GitHub Actions

## Описание архитектуры

### Удалённое хранение состояния

Конфигурация backend находится в `backend.tf` каждого окружения. Terraform state хранится в бакете Yandex Object Storage и не сохраняется локально.
Локальные файлы `terraform.tfstate` и служебный каталог `.terraform` исключены из Git через `.gitignore`.

Для каждого окружения используется отдельный ключ в бакете:
  - `dev/terraform.tfstate`;
  - `stage/terraform.tfstate`;
  - `prod/terraform.tfstate`.

Для возможности восстановить предыдущую версию состояния используется версионирование Object Storage.
Одновременные запуски GitHub Actions для одного окружения ограничены настройкой `concurrency`. Эта настройка не защищает от параллельного запуска Terraform вне GitHub Actions, например локально на компьютере разработчика.
Для ручного подтверждения запуска `terraform apply` используется параметр `auto_approve`.

### Режимы запуска workflow

1. При `push` или `pull_request` в `main` автоматически выполняются `fmt`, `init`, `validate` и `plan` для окружения `dev`. 
2. При ручном запуске workflow можно выбрать окружение `dev`, `stage` или `prod`.

  Если `auto_approve=false`, выполняется только проверка и формирование `tfplan`.
  Если `auto_approve=true`, после успешного `plan` выполняется `terraform apply` для выбранного окружения.

Для `stage` и `prod` в настройках GitHub Environments рекомендуется включить required reviewers.

## Структура проекта

- `.github/workflows/terraform.yml`

  Конфигурация CI/CD-пайплайна GitHub Actions

  *Для запуска в реальном репозитории GitHub этот файл должен находиться в корневой директории `.github/workflows/`.*
- `modules/vm/`

  Переиспользуемый модуль ВМ.
- `envs/dev/`, `envs/stage/`, `envs/prod/`

  Изолированные окружения, каждое из которых содержит `backend.tf`, `providers.tf`, `main.tf`, `variables.tf` и `<env>.tfvars`.

## Необходимые секреты (GitHub Secrets)

Для работы пайплайна в настройках репозитория (`Settings -> Secrets and variables -> Actions`) должны быть заданы следующие секреты:

| Секрет           | Переменная окружения в CI | Описание                                                      |
|------------------|---------------------------|---------------------------------------------------------------|
| `YC_TOKEN`       | `YC_TOKEN`                | IAM-токен или OAuth-токен для доступа к Yandex Cloud          |
| `YC_CLOUD_ID`    | `YC_CLOUD_ID`             | Идентификатор облака в Yandex Cloud                           |
| `YC_FOLDER_ID`   | `YC_FOLDER_ID`            | Идентификатор рабочего каталога в Yandex Cloud                |
| `S3_ACCESS_KEY`  | `AWS_ACCESS_KEY_ID`       | Статический ключ доступа сервисного аккаунта к Object Storage |
| `S3_SECRET_KEY`  | `AWS_SECRET_ACCESS_KEY`   | Секретный ключ доступа сервисного аккаунта к Object Storage   |
| `SSH_PUBLIC_KEY` | `TF_VAR_ssh_public_key`   | Публичный SSH-ключ для доступа к создаваемым ВМ               |

## Описание скриптов и этапов CI/CD-пайплайна

Содержимое пайплайна:

### 1. `validate-and-plan` – Проверка и планирование
Запускается автоматически при `push` или `pull_request` в ветку `main` (для окружения `dev`), а также при ручном запуске (`workflow_dispatch`) для выбранного окружения (`dev`, `stage` или `prod`):
Шаги:
1. `terraform fmt -check -recursive ../../` – проверяет форматирование Terraform.
2. `terraform init -input=false` – инициализирует провайдер `yandex-cloud/yandex` и подключается к S3.
3. `terraform validate` – проверяет конфигурацию.
4. `terraform plan -input=false -var-file="<env>.tfvars" -out=tfplan` – формирует план изменений и сохраняет его в бинарный файл `tfplan`.
5. `actions/upload-artifact` – передаёт сформированный файл `tfplan` на следующий этап.

### 2. `apply` – Применение изменений по кнопке
Запускается только вручную через интерфейс GitHub Actions (`Run workflow`) с установленным флагом подтверждения `auto_approve = true` и после успешного завершения `validate-and-plan`:
Шаги:
1. `actions/download-artifact` — скачивает проверенный файл `tfplan` из предыдущего шага (гарантирует, что будет применено ровно то, что было рассчитано на этапе `plan`).
2. `terraform init` — инициализирует рабочую директорию и S3.
3. `terraform apply -auto-approve tfplan` — применяет сохранённый план развёртывания и обновляет состояние в S3.

### Дополнительные настройки workflow

- `permissions: contents: read` ограничивает права `GITHUB_TOKEN` только чтением содержимого репозитория.
- `concurrency` запрещает одновременное выполнение нескольких запусков workflow для одного окружения.
- Фильтр `paths` запускает workflow при изменении Terraform-кода в `Task2Advanced` или самого файла `.github/workflows/terraform.yml`.

## Перед первым запуском

1. Создать бакет Yandex Object Storage для Terraform state.
2. Включить версионирование бакета.
3. Убедиться, что сервисный аккаунт имеет права на чтение и запись объектов state.
4. Указать реальные идентификаторы подсетей в `.tfvars`.
5. Создать GitHub Environments `dev`, `stage` и `prod`.
6. Для `stage` и `prod` настроить required reviewers.
7. Добавить необходимые секреты в GitHub Secrets.