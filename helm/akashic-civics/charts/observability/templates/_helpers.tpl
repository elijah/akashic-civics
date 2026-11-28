{{- define "akashic-civics.observability.prometheus.fullname" -}}
{{- if .Values.prometheus.fullnameOverride }}
{{- .Values.prometheus.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.observability.prometheus.name" -}}
{{- default "prometheus" .Values.prometheus.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.prometheus.configmap.fullname" -}}
{{- printf "%s-%s" (include "akashic-civics.observability.prometheus.fullname" .) "config" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.prometheus.labels" -}}
helm.sh/chart: {{ include "akashic-civics.observability.chart" . }}
{{ include "akashic-civics.observability.prometheus.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.observability.loki.fullname" -}}
{{- if .Values.loki.fullnameOverride }}
{{- .Values.loki.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.observability.loki.name" -}}
{{- default "loki" .Values.loki.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.loki.configmap.fullname" -}}
{{- printf "%s-%s" (include "akashic-civics.observability.loki.fullname" .) "config" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.loki.labels" -}}
helm.sh/chart: {{ include "akashic-civics.observability.chart" . }}
{{ include "akashic-civics.observability.loki.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.observability.grafana.fullname" -}}
{{- if .Values.grafana.fullnameOverride }}
{{- .Values.grafana.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.observability.grafana.name" -}}
{{- default "grafana" .Values.grafana.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.grafana.configmap.fullname" -}}
{{- printf "%s-%s" (include "akashic-civics.observability.grafana.fullname" .) "config" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.grafana.labels" -}}
helm.sh/chart: {{ include "akashic-civics.observability.chart" . }}
{{ include "akashic-civics.observability.grafana.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.observability.jaeger.fullname" -}}
{{- if .Values.jaeger.fullnameOverride }}
{{- .Values.jaeger.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.observability.jaeger.name" -}}
{{- default "jaeger" .Values.jaeger.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.jaeger.labels" -}}
helm.sh/chart: {{ include "akashic-civics.observability.chart" . }}
{{ include "akashic-civics.observability.jaeger.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.observability.alertmanager.fullname" -}}
{{- if .Values.alertmanager.fullnameOverride }}
{{- .Values.alertmanager.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.observability.alertmanager.name" -}}
{{- default "alertmanager" .Values.alertmanager.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.alertmanager.configmap.fullname" -}}
{{- printf "%s-%s" (include "akashic-civics.observability.alertmanager.fullname" .) "config" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.observability.alertmanager.labels" -}}
helm.sh/chart: {{ include "akashic-civics.observability.chart" . }}
{{ include "akashic-civics.observability.alertmanager.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.observability.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}