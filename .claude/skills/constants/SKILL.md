---
name: constants
description: How to treat constants in this project — inline single-use constants, and encapsulate fixed constants as defaults of a config class. Use when writing or reviewing code that declares module-level constants.
---

# Constants

## Single-use constants

A constant that is declared once and read once is written inline at its only use. The name adds nothing when the value sits right where it is read.

```ts
// ✅
requestHeaders.set('X-NEXT-INTL-LOCALE', locale);

// ❌
const LOCALE_HEADER = 'X-NEXT-INTL-LOCALE';
requestHeaders.set(LOCALE_HEADER, locale);
```

Constants read in more than one place stay named.

## Constants that will not be extended

A constant that is read in more than one place and has no plan to grow into a list, a set of variants, or an externally supplied setting becomes a default value of a config class. The class owns the value, and callers read it from an instance.

```ts
// ✅
export class PackageListConfig {
  pageSize = 10;
  retainedFinishedEvents = 50;
}

// ❌
export const PAGE_SIZE = 10;
export const RETAINED_FINISHED_EVENTS = 50;
```

Do not create a config class for a value that is used once; inline it instead.
