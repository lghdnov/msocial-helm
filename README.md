# msocial Helm Chart

Helm чарт для деплоя [Matrix Social](https://github.com/lghdnov/msocial) в Kubernetes.

- **Образ**: `glitchcat/msocial:main`
- **Порты**: `8080` (API), `8081` (Actuator / health probes)

---

## Содержание

- [Требования](#требования)
- [Быстрый старт](#быстрый-старт)
- [Параметры](#параметры)
  - [Глобальные параметры](#глобальные-параметры)
  - [Конфигурация приложения](#конфигурация-приложения)
  - [PostgreSQL (subchart)](#postgresql-subchart)
  - [Внешняя база данных](#внешняя-база-данных)
  - [Ingress](#ingress)
  - [Масштабирование и отказоустойчивость](#масштабирование-и-отказоустойчивость)
- [Примеры установки](#примеры-установки)
  - [Встроенный PostgreSQL](#встроенный-postgresql)
  - [Внешний PostgreSQL](#внешний-postgresql)
  - [Существующий Secret для пароля БД](#существующий-secret-для-пароля-бд)
  - [Существующий Secret для JWT](#существующий-secret-для-jwt)
- [Обновление чарта](#обновление-чарта)
- [Удаление](#удаление)

---

## Требования

- Kubernetes 1.25+
- Helm 3.10+

---

## Быстрый старт

```bash
# Добавьте репозиторий (если используете OCI, не требуется)
helm dependency update ./msocial-helm

# Установка с дефолтными значениями (создаётся PostgreSQL внутри кластера)
helm install msocial ./msocial-helm

# Проверка статуса
kubectl get pods -l app.kubernetes.io/name=msocial
```

---

## Параметры

### Глобальные параметры

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `replicaCount` | Количество реплик приложения | `1` |
| `image.repository` | Docker-репозиторий | `glitchcat/msocial` |
| `image.tag` | Тег образа | `main` |
| `image.pullPolicy` | Политика загрузки образа | `IfNotPresent` |
| `service.type` | Тип Kubernetes Service | `ClusterIP` |
| `service.port` | Порт сервиса | `8080` |
| `resources` | Лимиты и запросы ресурсов | `{}` |
| `nodeSelector` | Селектор нод | `{}` |
| `tolerations` | Толерейшены | `[]` |
| `affinity` | Аффинити подов | `{}` |

### Конфигурация приложения

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `app.serverPort` | Порт приложения | `8080` |
| `app.logLevel` | Уровень логирования (DEBUG, INFO, WARN, ERROR) | `INFO` |
| `app.jwt.secret` | JWT-секрет для подписи токенов. Если не задан генерируется автоматически | `""` |
| `app.jwt.existingSecret` | Использовать существующий Secret для JWT | `""` |
| `app.jwt.existingSecretKey` | Ключ в существующем Secret для JWT | `jwt-secret` |
| `app.jwt.expiration` | Время жизни JWT в миллисекундах | `86400000` |
| `app.storage.type` | Тип хранилища для медиaфайлов (local) | `local` |
| `app.auth.dev.skipVerify` | Опасно! Пропускать oidc верификацию в dev-режиме | `false` |
| `persistence.enabled` | Включить PVC для локальных uploads | `false` |
| `persistence.size` | Размер PVC | `5Gi` |

### PostgreSQL (subchart)

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `postgresql.enabled` | Использовать встроенный PostgreSQL (Bitnami) | `true` |
| `postgresql.auth.username` | Имя пользователя БД | `postgres` |
| `postgresql.auth.password` | Пароль пользователя БД | `""` (автогенерация) |
| `postgresql.auth.database` | Имя базы данных | `msocial` |
| `postgresql.auth.existingSecret` | Использовать существующий Secret для пароля БД | `""` |
| `postgresql.primary.persistence.size` | Размер диска PostgreSQL | `8Gi` |

### Внешняя база данных

Используется, когда `postgresql.enabled: false`.

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `externalDatabase.host` | Хост внешнего PostgreSQL | `""` |
| `externalDatabase.port` | Порт внешнего PostgreSQL | `5432` |
| `externalDatabase.database` | Имя базы данных | `msocial` |
| `externalDatabase.username` | Имя пользователя | `""` |
| `externalDatabase.password` | Пароль пользователя | `""` |
| `externalDatabase.existingSecret` | Использовать существующий Secret | `""` |
| `externalDatabase.existingSecretPasswordKey` | Ключ пароля в существующем Secret | `""` |

### Ingress

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `ingress.enabled` | Включить Ingress | `false` |
| `ingress.className` | Имя IngressClass | `""` |
| `ingress.hosts` | Список хостов и путей | `[{host: msocial.local, paths: [/]}]` |
| `ingress.tls` | Настройка TLS | `[]` |

### Масштабирование и отказоустойчивость

| Параметр | Описание | Значение по умолчанию |
|----------|----------|----------------------|
| `autoscaling.enabled` | Включить HPA | `false` |
| `autoscaling.minReplicas` | Минимальное число реплик | `1` |
| `autoscaling.maxReplicas` | Максимальное число реплик | `5` |
| `pdb.enabled` | Включить PodDisruptionBudget | `false` |
| `pdb.minAvailable` | Минимальное количество доступных подов | `1` |

---

## Примеры установки

### Встроенный PostgreSQL

```bash
helm install msocial ./msocial-helm \
  --set postgresql.enabled=true \
  --set postgresql.auth.password=SuperSecretPassword123 \
  --set postgresql.auth.database=msocial \
  --set app.jwt.secret=MyVeryStrongJWTSecretKeyForProd
```

### Внешний PostgreSQL

```bash
helm install msocial ./msocial-helm \
  --set postgresql.enabled=false \
  --set externalDatabase.host=postgres.example.com \
  --set externalDatabase.port=5432 \
  --set externalDatabase.database=msocial \
  --set externalDatabase.username=msocial \
  --set externalDatabase.password=SecretPassword \
  --set app.jwt.secret=MyVeryStrongJWTSecretKeyForProd
```

### Существующий Secret для пароля БД

```bash
# Сначала создайте Secret
kubectl create secret generic my-db-secret \
  --from-literal=password=SuperSecretPassword123

# Установите чарт с использованием существующего Secret
helm install msocial ./msocial-helm \
  --set postgresql.enabled=false \
  --set externalDatabase.host=postgres.example.com \
  --set externalDatabase.username=msocial \
  --set externalDatabase.existingSecret=my-db-secret \
  --set externalDatabase.existingSecretPasswordKey=password
```

При использовании **встроенного** PostgreSQL с существующим Secret:

```bash
kubectl create secret generic my-db-secret \
  --from-literal=password=SuperSecretPassword123

helm install msocial ./msocial-helm \
  --set postgresql.enabled=true \
  --set postgresql.auth.existingSecret=my-db-secret
```

### Существующий Secret для JWT

```bash
kubectl create secret generic my-jwt-secret \
  --from-literal=jwt-secret=MyVeryStrongJWTSecretKeyForProd

helm install msocial ./msocial-helm \
  --set app.jwt.existingSecret=my-jwt-secret \
  --set app.jwt.existingSecretKey=jwt-secret
```

---

## Обновление чарта

```bash
helm upgrade msocial ./msocial-helm \
  --set postgresql.enabled=true \
  --set image.tag=new-version
```

---

## Удаление

```bash
helm uninstall msocial
```

> **Внимание**: при удалении Helm release с `postgresql.enabled=true` данные PostgreSQL **не удалятся**, если у вас включен `persistentVolumeClaimRetentionPolicy` или используется стандартный PVC. PVC останется в кластере для предотвращения случайной потери данных. Удалите его вручную при необходимости:
>
> ```bash
> kubectl delete pvc -l app.kubernetes.io/instance=msocial
> ```
