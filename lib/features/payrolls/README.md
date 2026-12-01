# payrolls

Payslips.

- `shared/repos/payroll_service.dart`: `PayrollRepo`. List and details from `rm_payroll/v1/payroll` (`EndpointsNames.payGetPosts` / `payGetPost`), filtered by employee for managers.
- `payroll_list/`: `PayrollsListViewModel.initializePayrollsListScreen` loads the list. `PayrollListItemWidget` opens the details and shows the approval status (`PayrollStatusBadge`), since a manager also gets the payrolls that are not approved yet.
- `payroll_details/`: `PayrollDetailsViewModel` loads one payroll (gross, deductions, bonuses, special bonuses, net, status). It can download the PDF from `rm_payroll/v1/payroll/{id}/pdf` and show it in `PdfViewerScreen`. On web the PDF is fetched with the token through `DioHelper.getDataAsBytes`, checked to really be a PDF (starts with `%PDF`), then opened in a new tab and downloaded. If the server sends JSON instead, its message is shown with `AlertsService`. The backend must return CORS headers on this response for the web app to read it.
- `SecureScreen` (in `payroll_details_screen.dart`) calls the native method channel `com.rightminddev.rmemp/secure` (`enableSecureFlag`) so that salary screens cannot be captured on Android.
- `shared/models/`: `PayrollModel`, `PayrollListItemModel`.
