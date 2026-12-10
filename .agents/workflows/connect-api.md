# /connect-api Workflow

## Trigger
Use when connecting an existing mock or prototype feature to a real API endpoint.

## Steps
1. Add the endpoint constant to `ApisEndpoints` in `lib/core/network/api_end_points.dart`.
2. Update `<feature_name>_remote_data_source.dart` to inject `ApiService` and invoke `_apiService.get(...)` / `post(...)`.
3. Ensure `<feature_name>_model.dart` safely parses JSON in `fromJson(Map<String, dynamic> json)`.
4. In Repository Impl, call the remote data source, handling exceptions and mapping to `ServerFailure` or rethrowing `Failure`.
5. In Cubit (`presentation/manager/`):
   - On Failure: emit `<Feature>Error(message: failure.errorMessage)`.
   - On Success: emit `<Feature>Loaded(data: result)`.
6. Verify UI handles all states (`CustomShimmer` or `CustomCircleProgressIndicator` for loading, `CustomErrorWidget` with retry on failure, `CustomEmptyWidget` on empty lists).