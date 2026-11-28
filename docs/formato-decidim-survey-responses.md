# Formato `decidim.survey.responses`

## Tipos comunes

```ts
type Uuid = string; // /^[0-9a-f]{8}-[0-9a-f]{4}-8[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/

interface Integrity {
  algorithm: "HMAC-SHA256";
  canonicalization: "JCS";
  key_id: string;
  signature: string; // base64url
}
```

## Esquema

```ts
interface SurveyResponsesFile {
  format: "decidim.survey.responses";
  version: 1;
  exported_at?: string;              // ISO 8601
  target: { survey_uuid: Uuid };
  options?: {
    on_existing?: "skip" | "replace" | "error";   // default "skip"
    validation?: "strict" | "lenient";           // default "strict"
    enforce_display_conditions?: boolean;        // default true
    publish_events?: boolean;                    // default false
  };
  submissions: Submission[];
  integrity?: Integrity;
}

interface Submission {
  uuid?: Uuid;
  external_id?: string;              // obligatorio si respondent.kind = "anonymous"
  respondent: Respondent;
  submitted_at?: string;             // ISO 8601
  locale?: string;
  ip?: string;
  answers: Answer[];
}

type Respondent =
  | { kind: "existing"; respondent_uuid: Uuid }
  | { kind: "anonymous" }
  | { kind: "user"; email?: string; nickname?: string };

interface AnswerBase {
  question: Uuid;
  type: string;
}

interface ChoiceSelection {
  option: Uuid;
  free_text?: string;
}

interface TextAnswer extends AnswerBase {
  type: "short_response" | "long_response";
  body: string;
}
interface SingleOptionAnswer extends AnswerBase {
  type: "single_option";
  selection: ChoiceSelection;
}
interface MultipleOptionAnswer extends AnswerBase {
  type: "multiple_option";
  selections: ChoiceSelection[];
}
interface SortingAnswer extends AnswerBase {
  type: "sorting";
  ranking: Uuid[];                   // todas las opciones, en orden
}
interface MatrixSingleAnswer extends AnswerBase {
  type: "matrix_single";
  rows: { row: Uuid; selection: ChoiceSelection }[];
}
interface MatrixMultipleAnswer extends AnswerBase {
  type: "matrix_multiple";
  rows: { row: Uuid; selections: ChoiceSelection[] }[];
}
interface FilesAnswer extends AnswerBase {
  type: "files";
  files: FileUpload[];
}

interface FileUpload {
  filename: string;
  content_type: string;
  title?: string;
  base64: string;
}

type Answer =
  | TextAnswer | SingleOptionAnswer | MultipleOptionAnswer | SortingAnswer
  | MatrixSingleAnswer | MatrixMultipleAnswer | FilesAnswer;
```

## Ejemplo

```json
{
  "format": "decidim.survey.responses",
  "version": 1,
  "target": { "survey_uuid": "4a8f2e61-07c3-8d95-b1e4-6f2a9c0d3b78" },
  "options": { "on_existing": "skip", "validation": "strict" },
  "submissions": [
    {
      "external_id": "paper-form-016",
      "respondent": { "kind": "anonymous" },
      "submitted_at": "2026-11-20T14:05:00Z",
      "locale": "en",
      "answers": [
        { "question": "0fabeb5c-82f6-810c-b48d-fbbc308b6578", "type": "single_option",
          "selection": { "option": "9c41d2e7-5a08-8b36-a2f9-e1c7d4b05a63" } },
        { "question": "71e0c9b4-3d26-8f5a-8c17-b9a4e2d6f031", "type": "short_response",
          "body": "Sweet and tropical" }
      ]
    },
    {
      "uuid": "2d7b9e04-f1a3-8c62-95e8-07c4b1d3a9f5",
      "respondent": { "kind": "existing", "respondent_uuid": "b65e1a93-4c0f-8d27-ab38-e9f2c7d14056" },
      "submitted_at": "2026-11-21T09:30:00Z",
      "answers": [
        { "question": "0fabeb5c-82f6-810c-b48d-fbbc308b6578", "type": "single_option",
          "selection": { "option": "d83b6f15-c94e-8027-9e5d-3a1f7b2c8e46", "free_text": "Guava" } }
      ]
    }
  ]
}
```
