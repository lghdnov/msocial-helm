{{/*
Expand the name of the chart.
*/}}
{{- define "msocial.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "msocial.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "msocial.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "msocial.labels" -}}
helm.sh/chart: {{ include "msocial.chart" . }}
{{ include "msocial.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "msocial.selectorLabels" -}}
app.kubernetes.io/name: {{ include "msocial.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "msocial.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "msocial.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
PostgreSQL fullname (from subchart)
*/}}
{{- define "msocial.postgresql.fullname" -}}
{{- if .Values.postgresql.fullnameOverride }}
{{- .Values.postgresql.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-postgresql" .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Determine the database host
*/}}
{{- define "msocial.database.host" -}}
{{- if .Values.postgresql.enabled }}
{{- include "msocial.postgresql.fullname" . }}
{{- else }}
{{- required "A valid externalDatabase.host is required when postgresql.enabled=false" .Values.externalDatabase.host }}
{{- end }}
{{- end }}

{{/*
Determine the database port
*/}}
{{- define "msocial.database.port" -}}
{{- if .Values.postgresql.enabled }}
{{- .Values.postgresql.primary.service.ports.postgresql | default 5432 }}
{{- else }}
{{- .Values.externalDatabase.port | default 5432 }}
{{- end }}
{{- end }}

{{/*
Determine the database name
*/}}
{{- define "msocial.database.name" -}}
{{- if .Values.postgresql.enabled }}
{{- .Values.postgresql.auth.database | default "msocial" }}
{{- else }}
{{- .Values.externalDatabase.database | default "msocial" }}
{{- end }}
{{- end }}

{{/*
Determine the database user
*/}}
{{- define "msocial.database.user" -}}
{{- if .Values.postgresql.enabled }}
{{- .Values.postgresql.auth.username | default "postgres" }}
{{- else }}
{{- required "A valid externalDatabase.username is required when postgresql.enabled=false" .Values.externalDatabase.username }}
{{- end }}
{{- end }}

{{/*
Determine the database URL
*/}}
{{- define "msocial.database.url" -}}
{{- printf "jdbc:postgresql://%s:%s/%s" (include "msocial.database.host" .) (include "msocial.database.port" . | toString) (include "msocial.database.name" .) }}
{{- end }}

{{/*
Determine the database secret name
*/}}
{{- define "msocial.database.secretName" -}}
{{- if .Values.postgresql.enabled }}
{{- if .Values.postgresql.auth.existingSecret }}
{{- .Values.postgresql.auth.existingSecret }}
{{- else }}
{{- include "msocial.postgresql.fullname" . }}
{{- end }}
{{- else if .Values.externalDatabase.existingSecret }}
{{- .Values.externalDatabase.existingSecret }}
{{- else }}
{{- include "msocial.fullname" . }}
{{- end }}
{{- end }}

{{/*
Determine the database password key
*/}}
{{- define "msocial.database.secretKey" -}}
{{- if .Values.postgresql.enabled }}
{{- if .Values.postgresql.auth.secretKeys.adminPasswordKey }}
{{- .Values.postgresql.auth.secretKeys.adminPasswordKey }}
{{- else }}
{{- "password" }}
{{- end }}
{{- else if .Values.externalDatabase.existingSecretPasswordKey }}
{{- .Values.externalDatabase.existingSecretPasswordKey }}
{{- else }}
{{- "db-password" }}
{{- end }}
{{- end }}

{{/*
JWT Secret - auto-generate if not provided
*/}}
{{- define "msocial.jwtSecret" -}}
{{- if .Values.app.jwt.existingSecret }}
{{- /* User provided an existing secret, we don't generate one */ -}}
{{- else if .Values.app.jwt.secret }}
{{- .Values.app.jwt.secret }}
{{- else }}
{{- randAlphaNum 32 }}
{{- end }}
{{- end }}
