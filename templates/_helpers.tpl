{{/*
Expand the name of the chart.
*/}}
{{- define "paperless-stack.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "paperless-stack.fullname" -}}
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
{{- define "paperless-stack.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "paperless-stack.labels" -}}
helm.sh/chart: {{ include "paperless-stack.chart" . }}
{{ include "paperless-stack.selectorLabels" . }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "paperless-stack.selectorLabels" -}}
app.kubernetes.io/name: {{ include "paperless-stack.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "paperless-stack.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "paperless-stack.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Common annotations
*/}}
{{- define "paperless-stack.annotations" -}}
{{- if .Values.global.annotations }}
{{- toYaml .Values.global.annotations }}
{{- end }}
{{- end }}

{{/*
Build environment variables from map
*/}}
{{- define "paperless-stack.envMap" -}}
{{- range $key, $value := . }}
- name: {{ $key }}
  value: {{ $value | quote }}
{{- end }}
{{- end }}

{{/*
Name of the Secret holding passwords, keys and tokens
*/}}
{{- define "paperless-stack.secretName" -}}
{{- .Values.secrets.existingSecret | default (printf "%s-secrets" (include "paperless-stack.fullname" .)) }}
{{- end }}

{{/*
env entry read from that Secret: (list $ "ENV_NAME" "secret-key")
*/}}
{{- define "paperless-stack.secretEnv" -}}
- name: {{ index . 1 }}
  valueFrom:
    secretKeyRef:
      name: {{ include "paperless-stack.secretName" (index . 0) }}
      key: {{ index . 2 }}
{{- end }}
