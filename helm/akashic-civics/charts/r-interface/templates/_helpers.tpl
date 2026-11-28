{{- define "akashic-civics.r-interface.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.r-interface.fullname" -}}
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

{{- define "akashic-civics.r-interface.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "akashic-civics.r-interface.labels" -}}
helm.sh/chart: {{ include "akashic-civics.r-interface.chart" . }}
{{ include "akashic-civics.r-interface.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "akashic-civics.r-interface.selectorLabels" -}}
app.kubernetes.io/name: {{ include "akashic-civics.r-interface.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}