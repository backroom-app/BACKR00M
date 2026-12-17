#!/bin/zsh
cd "${0:A:h}/../.."
app=$PWD/Backroom
fail=0
reports=$app/Backend/Support/CrashReports.swift
launch=$app/App/BackroomApp.swift
settings=$app/Backend/Settings/ModSettings.swift
view=$app/Views/Settings/BackendSettingsView.swift
[[ -f $reports ]] || { print -r -- "FAIL $reports is gone"; exit 1 }
awk '/^ *#if DEBUG/{d++} /^ *#endif/{if(d)d--} /CrashReports\.start\(\)/{ if(!d) found=1 } END{exit !found}' $launch \
  || { print -r -- "FAIL CrashReports.start() is not called at launch outside #if DEBUG (crash reports in every build)"; fail=1 }
for banned in 'identifierForVendor' 'advertisingIdentifier' 'Authorization' 'CreateService' 'accessToken' 'socialUserID' 'deviceCheck' 'DCDevice' 'URLSession.shared' 'jsonRepresentation().write'; do
  grep -qF -- "$banned" $reports && { print -r -- "FAIL crash reports use $banned: they go out with no account, token or device id"; fail=1 }
done
grep -qF 'let raw = payloads.map { $0.jsonRepresentation() }' $reports && grep -qF 'CrashScrub.reports(fromPayload: $0, ownImages: own, names: names)' $reports \
  || { print -r -- "FAIL MetricKit payloads are not read only through CrashScrub"; fail=1 }
grep -qF 'guard let body = CrashScrub.encoded(report)' $reports \
  || { print -r -- "FAIL a crash report is sent without CrashScrub.encoded"; fail=1 }
grep -qF 'guard allowed else { return }' $reports || { print -r -- "FAIL MetricKit payloads are kept while Share Crash Reports is off"; fail=1 }
grep -qF 'guard CrashReports.allowed else { clear(); return }' $reports || { print -r -- "FAIL the outbox sends while Share Crash Reports is off"; fail=1 }
grep -qF 'await CrashOutboxFile.shared.clear()' $reports || { print -r -- "FAIL turning Share Crash Reports off keeps queued reports"; fail=1 }
grep -qF 'NetworkActivity.note(request.url, "Crash reports")' $reports || { print -r -- "FAIL crash reports are missing from Network Activity"; fail=1 }
grep -qF 'URLSessionConfiguration.ephemeral' $reports && grep -qF 'httpCookieStorage = nil' $reports \
  || { print -r -- "FAIL crash reports do not use their own cookie-less session"; fail=1 }
grep -qE 'applicationSupportDirectory' $reports && ! grep -qE 'DatabaseStore\.folder|documentDirectory' $reports \
  || { print -r -- "FAIL the crash outbox is not kept in Application Support (out of Documents and the Files app)"; fail=1 }
grep -qF 'shareCrashReports = defaults.object(forKey: CrashReports.settingKey) as? Bool ?? true' $settings \
  || { print -r -- "FAIL Share Crash Reports is not on by default"; fail=1 }
grep -qF 'FileDefaults.shared.object(forKey: settingKey) as? Bool ?? true' $reports \
  || { print -r -- "FAIL the sender and the switch read different defaults"; fail=1 }
grep -qF 'Toggle("Share Crash Reports", isOn: $mod.shareCrashReports)' $view || { print -r -- "FAIL Settings has no Share Crash Reports switch"; fail=1 }
migration=$(ls supabase/migrations/*_crash_reports.sql 2>/dev/null | head -1)
[[ -n $migration ]] || { print -r -- "FAIL no crash_reports migration"; fail=1 }
grep -qF 'submit_crash_report' $reports || { print -r -- "FAIL the app does not send to submit_crash_report"; fail=1 }
for page in website/privacy.html docs/legal/PRIVACY.md; do
  grep -qi 'crash report' $page || { print -r -- "FAIL $page does not say crash reports are sent"; fail=1 }
  grep -qi '90 days' $page || { print -r -- "FAIL $page does not say how long crash reports are kept"; fail=1 }
  grep -qF 'Share Crash Reports' $page || { print -r -- "FAIL $page does not say how to turn crash reports off"; fail=1 }
done
grep -qF 'let copies = await Work.background(.userInitiated) { FreezeLog.redactedCopies(files, names: names) }' $app/Debug/FreezeLog.swift \
  && grep -qF 'Redactor.text(text, names: names).write(to: copy' $app/Debug/FreezeLog.swift \
  || { print -r -- "FAIL Share Freeze Log shares the logs without Redactor"; fail=1 }
grep -qF 'let names = await RedactionNames.current()' $reports || { print -r -- "FAIL crash reports are cleaned without the library's names"; fail=1 }
grep -qF 'return Redactor.text(flat, names: names)' $app/Core/Support/CrashScrub.swift || { print -r -- "FAIL CrashScrub cleans text with its own rules, not Redactor"; fail=1 }
grep -qF 'create trigger crash_reports_redact before insert or update on public.crash_reports' $migration \
  || { print -r -- "FAIL the server does not clean every stored crash report again"; fail=1 }
grep -qF 'Tests/Fixtures/redaction-samples.json' supabase/tests/crash_reports.sql && grep -qF 'Fixtures/redaction-samples.json' Tests/BackroomCoreTests/RedactorTests.swift \
  || { print -r -- "FAIL the app and the server are not tested on the same redaction samples"; fail=1 }
exit $fail
