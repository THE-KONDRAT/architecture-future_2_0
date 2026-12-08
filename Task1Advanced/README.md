# Модуль Terraform для развертывания ВМ в нескольких средах

Универсальный модуль Terraform (`modules/vm`) для создания виртуальной машины в Yandex Cloud с подключаемым дополнительным диском и сетевым интерфейсом.
Конфигурация разделена на три изолированных окружения: `dev`, `stage` и `prod`.

## Структура проекта (согласно заданию)

- `modules/vm/`      – переиспользуемый модуль ВМ:
    - `main.tf`      – описание ресурсов (`yandex_compute_instance`, `yandex_compute_disk`).
    - `outputs.tf`   – выходные значения
    - `variables.tf` – входные параметры модуля.
- `envs/dev/`        – конфигурация для среды разработки.
- `envs/stage/`      – конфигурация для тестовой среды.
- `envs/prod/`       – конфигурация для продуктивной среды.

Значения параметров для каждого окружения задаются в соответствующем `.tfvars`-файле.

## Входные параметры модуля (`modules/vm`)

|   Переменная   |              Тип               | Описание                                               |
|:--------------:|:------------------------------:|--------------------------------------------------------|
|   `vm_name`    |            `string`            | Имя виртуальной машины                                 |
|   `vm_zone`    |            `string`            | Зона доступности Yandex Cloud                          |
| `cores_number` |            `number`            | Количество ядер vCPU                                   |
|    `ram_gb`    |            `number`            | Объём оперативной памяти (ГБ)                          |
|   `image_id`   |            `string`            | ID образа загрузочного диска                           |
|     `disk`     | `object({ name, size, type })` | Параметры подключаемого дополнительного диска          |
|  `subnet_id`   |            `string`            | ID подсети для сетевого интерфейса                     |
|   `ssh_keys`   |            `string`            | Пользователь и публичный SSH-ключ (`user:ssh-rsa ...`) |

## Выходные значения (`outputs`)

|         Выход         | Описание                          |
|:---------------------:|-----------------------------------|
|        `vm_id`        | Идентификатор созданной ВМ        |
|       `vm_name`       | Имя созданной ВМ                  |
| `internal_ip_address` | Внутренний IPv4-адрес ВМ          |
| `external_ip_address` | Публичный IPv4-адрес ВМ           |
|  `secondary_disk_id`  | Идентификатор подключаемого диска |


## Инструкция по запуску

Перед выполнением `terraform plan` или `terraform apply` необходимо заменить
значения `subnet_id` в файлах:

- `envs/dev/dev.tfvars`;
- `envs/stage/stage.tfvars`;
- `envs/prod/prod.tfvars`.

Указанные значения являются примерами:

```hcl
subnet_id = "<dev-subnet-id>"
```

```hcl
subnet_id = "<stage-subnet-id>"
```

```hcl
subnet_id = "<prod-subnet-id>"
```

По умолчанию используется публичный ключ `~/.ssh/id_rsa.pub`.
Если ключ находится в другом месте, необходимо изменить значение `ssh_public_key_path` в соответствующем `.tfvars`-файле.


### 1. Аутентификация в Yandex Cloud

Задать переменные окружения с токеном и идентификаторами облака/каталога в зависимости от ОС:

Linux (Bash):
```bash
export YC_TOKEN="$(yc iam create-token)"
export YC_CLOUD_ID="$(yc config get cloud-id)"
export YC_FOLDER_ID="$(yc config get folder-id)"
```

Windows (PowerShell):
```powershell
$env:YC_TOKEN = yc iam create-token
$env:YC_CLOUD_ID = yc config get cloud-id
$env:YC_FOLDER_ID = yc config get folder-id
```

### 2. Развёртывание окружений

Команды ниже нужно выполнять из корневой директории `Task1Advanced`.
Дальнейшие команды для каждого окружения надо выполнять из корня для каждого окружения.

#### Окружение `dev`
```bash
cd envs/dev
terraform init
terraform plan -var-file="dev.tfvars"
terraform apply -var-file="dev.tfvars"
```

#### Окружение `stage`
```bash
cd envs/stage
terraform init
terraform plan -var-file="stage.tfvars"
terraform apply -var-file="stage.tfvars"
```

#### Окружение `prod`
```bash
cd envs/prod
terraform init
terraform plan -var-file="prod.tfvars"
terraform apply -var-file="prod.tfvars"
```

---

### 3. Удаление инфраструктуры

Для удаления созданных ресурсов в конкретном окружении необходимо выполнить внутри его папки (`envs/dev`, `envs/stage` или `envs/prod`) следующую команду:
```bash
terraform destroy -var-file="<имя_файла>.tfvars"
```