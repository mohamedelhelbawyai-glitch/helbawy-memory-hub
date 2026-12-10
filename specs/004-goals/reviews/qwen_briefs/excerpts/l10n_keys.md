### 5.2 New keys (add to `lib/l10n/app_en.arb` with an `@key` description, and to `lib/l10n/app_ar.arb`)

Text is taken from the spec's copy tables (`spec.md` *New or Changed Copy* and *Design copy reused as is*). Rows marked **derived** apply the approved copy to a plural form or a placeholder the spec did not spell out; they were approved at the plan checkpoint (Q2 default accepted, U13).

| Key | Placeholders | English | Arabic |
|---|---|---|---|
| `goalsTitle` | | Goals | الأهداف |
| `goalsTagline` | | Where you are heading, with a date to aim for. | وجهتك القادمة، مع تاريخ تسعى إليه. |
| `goalsAdd` | | Add goal | إضافة هدف |
| `goalsNewTitle` | | New goal | هدف جديد |
| `goalsEditTitle` | | Edit goal | تعديل الهدف |
| `goalsEmptyTitle` | | No goals yet | لا توجد أهداف بعد |
| `goalsEmptyBody` | | Write your first goal and give it a date. | اكتب هدفك الأول وحدّد له تاريخًا. |
| `goalsTabSummary` | `status` String, `count` int | {status} · {count} | {status} · {count} |
| `goalsHintTitle` | | Read 24 books this year | مثال: قراءة 24 كتابًا هذا العام |
| `fieldWhyItMatters` | | Why it matters | لماذا يهمني |
| `goalsHintWhy` | | Why this goal matters to you | لماذا يهمك هذا الهدف |
| `fieldArea` | | Area | المجال |
| `goalsHintArea` | | Personal | مثال: شخصي |
| `fieldTargetDate` | | Target date | التاريخ المستهدف |
| `fieldStatus` | | Status | الحالة |
| `fieldMilestones` | | Milestones | المراحل |
| `fieldProgress` | | Progress | التقدّم |
| `goalStatusInProgress` | | In progress | قيد التنفيذ |
| `goalStatusPlanned` | | Planned | مخطط |
| `goalStatusDone` | | Done | منجز |
| `goalStatusAbandoned` | | Abandoned | متروك |
| `goalOverdue` | | Overdue | متأخر |
| `goalDueToday` | | Due today | يستحق اليوم |
| `goalDaysLeft` | `n` int | `{n, plural, one{1 day left} other{{n} days left}}` | `{n, plural, one{باقي يوم واحد} two{باقي يومان} few{باقي {n} أيام} many{باقي {n} يومًا} other{باقي {n} يوم}}` (derived forms) |
| `goalOverdueBy` | `n` int | `{n, plural, one{Overdue by 1 day} other{Overdue by {n} days}}` | `{n, plural, one{متأخر يومًا واحدًا} two{متأخر يومين} few{متأخر {n} أيام} many{متأخر {n} يومًا} other{متأخر {n} يوم}}` (derived forms) |
| `goalTargetDateLine` | `date` String, `due` String | {date} · {due} | {date} · {due} |
| `goalAreaAndDate` | `area` String, `date` String | {area} · {date} | {area} · {date} |
| `goalNoValue` | | — | — |
| `goalPercent` | `progress` int | {progress}% | {progress}% |
| `goalProgressHelp` | | Drag to set progress in steps of 5%. | اسحب لضبط التقدّم بخطوات 5٪. |
| `goalProgressByMilestones` | | Set by your milestones | يُحدَّد من مراحلك |
| `goalMilestonesDone` | `done` int, `total` int | {done} / {total} done | {done} / {total} منجزة |
| `goalMilestonesSummary` | `done` int, `total` int, `progress` int | {done} / {total} done · Progress {progress}% | {done} / {total} منجزة · التقدّم {progress}% (derived order) |
| `goalReached` | | Goal reached. Nice work. | تحقق الهدف. أحسنت. |
| `goalSetAside` | | You set this goal aside. | وضعت هذا الهدف جانبًا. |
| `goalMilestonesEmpty` | | No milestones yet. Add steps to track this goal. | لا توجد مراحل بعد. أضف خطوات لتتابع هذا الهدف. |
| `goalMilestoneAdd` | | Add milestone | إضافة مرحلة |
| `goalMilestoneHint` | | Milestone | مرحلة |
| `goalMilestoneMoveUp` | | Move up | تحريك لأعلى |
| `goalMilestoneMoveDown` | | Move down | تحريك لأسفل |
| `goalMilestoneRemove` | | Remove milestone | إزالة المرحلة |
| `goalPastDateTitle` | | This date has passed | هذا التاريخ مضى |
| `goalPastDateBody` | | The target date is before today. Save the goal anyway? | التاريخ المستهدف قبل اليوم. هل تريد حفظ الهدف على أي حال؟ |
| `goalPastDateSave` | | Save anyway | حفظ على أي حال |
| `goalPastDateChange` | | Change date | تغيير التاريخ |
| `goalDoneQuestionTitle` | | Mark this goal as done? | هل تريد تعليم هذا الهدف كمنجز؟ |
| `goalDoneQuestionBody` | | Progress is at 100%. | وصل التقدّم إلى 100%. |
| `goalMarkDone` | | Mark as Done | تعليمه كمنجز |
| `goalNotNow` | | Not now | ليس الآن |
| `goalFavoriteAdd` | | Add to favorites | إضافة إلى المفضلة |
| `goalFavoriteRemove` | | Remove from favorites | إزالة من المفضلة |
| `goalsInProgressTitle` | | Goals in progress | أهداف قيد التنفيذ |
| `listSearchHint` | | Search in this list | ابحث في هذه القائمة |
| `listFilterSort` | | Filter and sort | تصفية وترتيب |
| `listFilterSortCount` | `n` int | Filter and sort ({n}) | تصفية وترتيب ({n}) |
| `listSortBy` | | Sort by | ترتيب حسب |
| `listSortUpdated` | | Recently updated | الأحدث تحديثًا |
| `listSortTitle` | | Title A to Z | العنوان من أ إلى ي |
| `listSortChip` | `sort` String | Sort by: {sort} | ترتيب حسب: {sort} (derived) |
| `listFavoritesOnly` | | Favorites only | المفضلة فقط |
| `listClearAll` | | Clear all | مسح الكل |
| `listShowCount` | `n` int | Show {n} | عرض {n} (derived) |
| `listRemoveFilter` | | Remove filter | إزالة عامل التصفية |
| `listNoMatchesTitle` | | No matches | لا نتائج مطابقة |
| `listNoMatchesBody` | | Nothing in this list matches those filters. Try fewer filters or a shorter word. | لا شيء في هذه القائمة يطابق عوامل التصفية. جرّب عوامل أقل أو كلمة أقصر. |

The "Target date" sort option reuses `fieldTargetDate`. 65 new keys; 43 reused. Run `flutter gen-l10n` after editing; never edit `lib/l10n/generated/`.
