# البدء السريع على جهاز جديد

هذه الخطوات مخصصة لجهاز ويندوز جديد يحتاج إلى تجهيز أدوات المطور فقط.

## 1. افتح مجلد الحزمة

افتح Command Prompt داخل مجلد:

```cmd
almaarefa-developer-workstation-kit
```

## 2. شغل القائمة

```cmd
install.cmd
```

## 3. ابدأ بالفحص

اختر:

```text
1. Audit only
```

راجع التقرير داخل مجلد `reports` والملخص المنسوخ إلى سطح المكتب.

## 4. ثبت الأدوات الأساسية عند الحاجة

اختر:

```text
2. Install Core Developer Tools
```

هذا الخيار يستخدم `winget` إذا كان متاحا، ويستخدم `npm.cmd` لتثبيت Codex. لا يثبت ERP ولا PostgreSQL Server ولا قواعد بيانات ولا مكونات VPS.

## 5. الأدوات الثقيلة اختيارية

اختر:

```text
3. Install Full Developer Tools
```

سيطلب تأكيدا صريحا قبل Docker Desktop و WSL و Ubuntu for WSL و Visual Studio Build Tools.

## 6. تحقق من النطاق

اختر:

```text
5. Verify safety scope
```

يجب أن تكون النتيجة `PASS` قبل مشاركة الحزمة أو استخدامها كإصدار.
