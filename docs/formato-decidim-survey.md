# Formato `decidim.survey`

## Tipos comunes

```ts
type Translated = { [locale: string]: string } & {
  machine_translations?: { [locale: string]: string };
};
type TranslatedHtml = Translated;

type Key  = string; // /^[a-z0-9_]{1,64}$/
type Uuid = string; // /^[0-9a-f]{8}-[0-9a-f]{4}-8[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
type Ref  = Key | Uuid;

interface Integrity {
  algorithm: "HMAC-SHA256";
  canonicalization: "JCS";
  key_id: string;
  signature: string; // base64url
}
```

## Esquema

```ts
interface SurveyExchangeFile {
  format: "decidim.survey";
  version: 1;
  decidim_version?: string;
  exported_at?: string;              // ISO 8601
  source?: { host?: string };
  mode?: "replace" | "merge";        // default "replace"
  survey: SurveyData;
  integrity?: Integrity;
}

interface SurveyData {
  uuid?: Uuid;
  settings?: SurveySettings;
  questionnaire: QuestionnaireData;
}

interface SurveySettings {
  starts_at?: string | null;
  ends_at?: string | null;
  allow_responses?: boolean;
  allow_unregistered?: boolean;
  allow_editing_responses?: boolean;
  clean_after_publish?: boolean;
  announcement?: TranslatedHtml;
}

interface QuestionnaireData {
  title: Translated;
  description?: TranslatedHtml;
  tos: TranslatedHtml;
  questions: Question[];             // orden = posición
}

interface QuestionBase {
  key: Key;
  uuid?: Uuid;
  deleted?: boolean;
  mandatory?: boolean;
  max_characters?: number;           // 0 = sin límite
  display_conditions?: DisplayCondition[];
}

interface WithBody {
  body: Translated;
  description?: Translated;
}

interface TextQuestion extends QuestionBase, WithBody {
  question_type: "short_response" | "long_response";
}
interface FilesQuestion extends QuestionBase, WithBody {
  question_type: "files";
}
interface SingleChoiceQuestion extends QuestionBase, WithBody {
  question_type: "single_option" | "sorting";
  response_options: ResponseOption[];
}
interface MultipleChoiceQuestion extends QuestionBase, WithBody {
  question_type: "multiple_option";
  response_options: ResponseOption[];
  max_choices?: number | null;
}
interface MatrixQuestion extends QuestionBase, WithBody {
  question_type: "matrix_single" | "matrix_multiple";
  response_options: [ResponseOption, ...ResponseOption[]];
  matrix_rows: [MatrixRow, ...MatrixRow[]];
  max_choices?: number | null;       // solo matrix_multiple
}
interface TitleAndDescription extends QuestionBase, WithBody {
  question_type: "title_and_description";
}
interface Separator extends QuestionBase {
  question_type: "separator";
}

type Question =
  | TextQuestion | FilesQuestion | SingleChoiceQuestion | MultipleChoiceQuestion
  | MatrixQuestion | TitleAndDescription | Separator;

interface ResponseOption {
  key: Key;
  uuid?: Uuid;
  deleted?: boolean;
  body: Translated;
  free_text?: boolean;
}

interface MatrixRow {
  key: Key;
  uuid?: Uuid;
  deleted?: boolean;
  body: Translated;
}

interface ConditionBase {
  uuid?: Uuid;
  deleted?: boolean;
  condition_question: Ref;
  mandatory?: boolean;
}

type DisplayCondition =
  | (ConditionBase & { condition_type: "responded" | "not_responded" })
  | (ConditionBase & { condition_type: "equal" | "not_equal"; response_option: Ref })
  | (ConditionBase & { condition_type: "match"; condition_value: Translated });
```

## Ejemplo

```json
{
  "format": "decidim.survey",
  "version": 1,
  "mode": "replace",
  "survey": {
    "settings": { "allow_responses": true, "allow_unregistered": false, "allow_editing_responses": false },
    "questionnaire": {
      "title": { "en": "Fruit Survey" },
      "description": { "en": "<p>Quick questions about your fruit habits.</p>" },
      "tos": { "en": "<p>Your responses will be used only for this survey.</p>" },
      "questions": [
        {
          "key": "favorite_fruit",
          "question_type": "single_option",
          "mandatory": true,
          "body": { "en": "What is your favorite fruit?" },
          "description": { "en": "Choose one" },
          "response_options": [
            { "key": "apple", "body": { "en": "Apple" } },
            { "key": "mango", "body": { "en": "Mango" } },
            { "key": "other", "body": { "en": "Other" }, "free_text": true }
          ]
        },
        {
          "key": "why_mango",
          "question_type": "short_response",
          "body": { "en": "Why mango?" },
          "display_conditions": [
            { "condition_question": "favorite_fruit", "condition_type": "equal", "response_option": "mango", "mandatory": true }
          ]
        },
        {
          "key": "rating",
          "question_type": "matrix_single",
          "body": { "en": "Rate each fruit" },
          "matrix_rows": [
            { "key": "apple", "body": { "en": "Apple" } },
            { "key": "mango", "body": { "en": "Mango" } }
          ],
          "response_options": [
            { "key": "bad",  "body": { "en": "Bad" } },
            { "key": "good", "body": { "en": "Good" } }
          ]
        },
        {
          "key": "comments",
          "question_type": "long_response",
          "body": { "en": "Anything else?" },
          "max_characters": 0
        }
      ]
    }
  }
}
```
