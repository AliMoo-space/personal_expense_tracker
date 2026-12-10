---
trigger: always_on
description: "Networking boundary (ApiService, ApisEndpoints) and error-to-Failure mapping rules for Serv5 Hub API integration."
---

# Network & API Integration Rules

## 1. Single Source of Truth
- The primary API specification and endpoints definition is located at `docs/app_collection.json`.
- Whenever analyzing, implementing, or updating network calls, endpoints, request payloads, or response models, always read their specifications directly from `docs/app_collection.json`.

## 2. Networking Boundary
- Never instantiate or configure `Dio` directly inside DataSources or Repositories.
- Inject `ApiService` via constructor injection (`getIt<ApiService>()`).
- API routes must reside as static constants in `lib/core/network/api_end_points.dart` inside the `ApisEndpoints` class. Never hardcode endpoint URLs.

## 3. Error & Failure Mapping
- `ApiService` encapsulates `Dio` calls with `_safeApiCall`, mapping `DioException` into `ServerFailure` (`lib/core/failure/failures.dart`).
- DataSources let failures propagate or handle network responses.
- Repositories catch exceptions, wrap them into `ServerFailure`, or rethrow existing `Failure` instances.
- Models parse responses using standard Dart null-safe map casting (e.g. `json['id'] as String?`).
- In prototype or mock phases, data sources return curated seed models matching design mockups until live backend endpoints are connected.