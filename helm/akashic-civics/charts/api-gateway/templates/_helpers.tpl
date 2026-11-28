{{- define "akashic-civics.api-gateway.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.api-gateway.fullname" -}}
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

{{- define "akashic-civics.api-gateway.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.api-gateway.labels" -}}
helm.sh/chart: {{ include "akashic-civics.api-gateway.chart" . }}
{{ include "akashic-civics.api-gateway.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.api-gateway.selectorLabels" -}}
app.kubernetes.io/name: {{ include "akashic-civics.api-gateway.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}