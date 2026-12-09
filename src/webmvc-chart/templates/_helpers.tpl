{{/*
Expand the name of the chart.
*/}}
{{- define "webmvc.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "webmvc.fullname" -}}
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
Namespace to deploy into: .Values.namespace (one of the Week 11 namespaces),
or the release namespace (helm -n) when it is empty.
*/}}
{{- define "webmvc.namespace" -}}
{{- default .Release.Namespace .Values.namespace }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "webmvc.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels (plus the Week 11 part-of and tier labels)
*/}}
{{- define "webmvc.labels" -}}
helm.sh/chart: {{ include "webmvc.chart" . }}
{{ include "webmvc.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: eshop
{{- with .Values.tier }}
tier: {{ . }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "webmvc.selectorLabels" -}}
app.kubernetes.io/name: {{ include "webmvc.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "webmvc.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "webmvc.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}
