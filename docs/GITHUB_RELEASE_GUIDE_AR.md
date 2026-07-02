# دليل نشر GitHub Release

النشر اختياري ولا يحدث تلقائيًا.

1. شغل `scripts\package_release.ps1` لإنشاء ZIP محلي داخل `dist`.
2. تأكد من وجود GitHub CLI.
3. سجل الدخول يدويًا عبر `gh auth login` إذا لزم.
4. شغل `scripts\publish_github_release.ps1` يدويًا.
5. اكتب YES عند التأكيد فقط إذا كنت تريد النشر.

السكربت يدعم اسم المستودع:

`almaarefa-developer-workstation-kit`

ويدعم tag مثل:

`v1.0.0`
