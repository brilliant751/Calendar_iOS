# 代码分析（Calendar App）

## 架构概览
- **模式**：SwiftUI + MVVM。`ContentView` 负责组合界面，`CalendarViewModel` 管理日期状态与视图模式，`EventStore` 维护事件数据并做本地持久化，`NotificationManager` 负责提醒调度。
- **数据流**：用户操作（选择日期/新增/编辑）→ 更新 `CalendarViewModel` / `EventStore` → `@Published` 触发界面刷新 → 持久化到 JSON，并同步调度/取消本地通知。
- **工具类**：`LunarFormatter` 独立为文件，提供农历字符串格式化；`GregorianHolidays` 维护常见固定日期节日映射；`SolarTerms` 提供二十四节气的常用公历日期（固定日，展示用途）。

## 关键逻辑片段

### 日历月份网格渲染
```swift
func daysInCurrentMonth() -> [Date] {
    guard let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayDate)),
          let range = calendar.range(of: .day, in: .month, for: firstDay) else { return [] }

    let firstWeekday = calendar.component(.weekday, from: firstDay)
    let offset = (firstWeekday - calendar.firstWeekday + 7) % 7   // 头部填充
    let totalDays = range.count + offset
    let trailing = (7 - totalDays % 7) % 7                        // 尾部填充

    return (0..<(totalDays + trailing)).compactMap { index in
        calendar.date(byAdding: .day, value: index - offset, to: firstDay)
    }
}
```
在 UI 中用 `LazyVGrid` 渲染，当前月、今日、选中态分别有不同的前景与背景。

### 事件新增/更新与提醒同步
```swift
func addOrUpdate(_ event: CalendarEvent) {
    if let index = events.firstIndex(where: { $0.id == event.id }) {
        events[index] = event
    } else {
        events.append(event)
    }
    persist()
    NotificationManager.shared.cancelReminder(for: event)
    NotificationManager.shared.scheduleReminder(for: event)
}
```
事件变更会先落盘，再重新注册对应的本地通知（若设置了提醒时间）。

### 本地提醒调度
```swift
func scheduleReminder(for event: CalendarEvent) {
    guard let minutes = event.remindMinutesBefore else { return }
    let triggerDate = event.startDate.addingTimeInterval(TimeInterval(-minutes * 60))
    guard triggerDate > Date() else { return }

    let trigger = UNCalendarNotificationTrigger(
        dateMatching: Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate),
        repeats: false
    )
    let content = UNMutableNotificationContent()
    content.title = event.title
    content.body = "即将开始：\(event.timeRangeLabel)"
    content.sound = .default
    UNUserNotificationCenter.current().add(.init(identifier: event.id.uuidString, content: content, trigger: trigger))
}
```
简单防御：若提醒时间早于当前时间则跳过，避免无效任务。

### 年份选择与跳转
- `ContentView` 在年视图下将标题变为可点击，弹出 `YearPickerSheet`。
- `YearPickerSheet` 以 10 年为一页，可前后翻页；点击年份后用 `Calendar.date(from:)` 将 `viewModel` 的 `displayDate`/`selectedDate` 置到该年 1 月 1 日，并收起弹窗。
- 年份文本使用纯字符串渲染，避免自动千分位分隔符。

### 农历显示
- `LunarFormatter` 使用农历 `Calendar(identifier: .chinese)` 取月份/日期，首日显示农历月份（含闰月标记），其余显示农历日名；内置常见农历节日（春节、元宵、端午、中秋、重阳等）。
- `MonthGridView`、`WeekStripView`、`DayHeaderView` 调用 `LunarFormatter.lunarText(for:)` 与 `lunarHoliday(for:)`，在日号旁优先显示节日，若无节日再展示农历信息。

### 公历固定节日显示
- `GregorianHolidays` 维护常见固定日期节日（元旦、情人节、劳动节、儿童节、国庆节、圣诞节等）。
- 日历单元优先显示公历节日，再回退到二十四节气、农历节日与农历信息；日视图抬头在节日/节气场景显示对应名称。

### 二十四节气显示
- `SolarTerms` 以固定公历日期映射节气（小寒到冬至），供展示使用（可能与当年精确节气存在1天偏差）。
- UI 优先级：公历节日 > 节气 > 农历节日 > 农历日期。

## 已知限制与优化方向
- 事件存储使用本地 JSON，未做版本迁移与合并策略；多设备同步可考虑引入 CloudKit。
- 未支持重复事件/周期性提醒，可在模型中增加重复规则并扩展调度逻辑。
- 目前未实现搜索与分类，可在 `EventStore` 中增加索引或标签字段，并在列表侧加过滤。
