/// Paths to the SVG icons in `assets/icons/`: the Lucide 0.460.0 set of the
/// design system (24 grid, 1.5 stroke). Render them with `AppIcon`.
///
/// Add a new icon from Lucide only when none of these fits, with one constant
/// per file, and list it in [all].
abstract final class AppAssetsIcons {
  static const String _folder = 'assets/icons';

  // sections
  static const String award = '$_folder/award.svg';
  static const String fileText = '$_folder/file-text.svg';
  static const String zap = '$_folder/zap.svg';
  static const String target = '$_folder/target.svg';
  static const String bookOpen = '$_folder/book-open.svg';

  // navigation
  static const String house = '$_folder/house.svg';
  static const String plus = '$_folder/plus.svg';
  static const String slidersVertical = '$_folder/sliders-vertical.svg';
  static const String chevronLeft = '$_folder/chevron-left.svg';
  static const String chevronRight = '$_folder/chevron-right.svg';
  static const String chevronUp = '$_folder/chevron-up.svg';
  static const String chevronDown = '$_folder/chevron-down.svg';
  static const String arrowLeft = '$_folder/arrow-left.svg';
  static const String arrowRight = '$_folder/arrow-right.svg';
  static const String x = '$_folder/x.svg';
  static const String ellipsis = '$_folder/ellipsis.svg';
  static const String search = '$_folder/search.svg';
  static const String list = '$_folder/list.svg';
  static const String layoutGrid = '$_folder/layout-grid.svg';

  // actions
  static const String pencil = '$_folder/pencil.svg';
  static const String trash2 = '$_folder/trash-2.svg';
  static const String check = '$_folder/check.svg';
  static const String copy = '$_folder/copy.svg';
  static const String save = '$_folder/save.svg';
  static const String download = '$_folder/download.svg';
  static const String upload = '$_folder/upload.svg';
  static const String share2 = '$_folder/share-2.svg';
  static const String filter = '$_folder/filter.svg';
  static const String arrowUpDown = '$_folder/arrow-up-down.svg';
  static const String link = '$_folder/link.svg';
  static const String paperclip = '$_folder/paperclip.svg';

  // privacy
  static const String lock = '$_folder/lock.svg';
  static const String fingerprint = '$_folder/fingerprint.svg';
  static const String delete = '$_folder/delete.svg';
  static const String shieldCheck = '$_folder/shield-check.svg';
  static const String key = '$_folder/key.svg';
  static const String eye = '$_folder/eye.svg';
  static const String eyeOff = '$_folder/eye-off.svg';
  static const String scanFace = '$_folder/scan-face.svg';
  static const String logOut = '$_folder/log-out.svg';

  // memory content
  static const String calendar = '$_folder/calendar.svg';
  static const String clock = '$_folder/clock.svg';
  static const String tag = '$_folder/tag.svg';
  static const String star = '$_folder/star.svg';
  static const String starFilled = '$_folder/star-filled.svg';
  static const String bookmark = '$_folder/bookmark.svg';
  static const String image = '$_folder/image.svg';
  static const String file = '$_folder/file.svg';
  static const String folder = '$_folder/folder.svg';
  static const String user = '$_folder/user.svg';
  static const String heart = '$_folder/heart.svg';
  static const String lightbulb = '$_folder/lightbulb.svg';
  static const String flag = '$_folder/flag.svg';
  static const String trophy = '$_folder/trophy.svg';
  static const String graduationCap = '$_folder/graduation-cap.svg';
  static const String notebookPen = '$_folder/notebook-pen.svg';
  static const String history = '$_folder/history.svg';
  static const String rotateCcw = '$_folder/rotate-ccw.svg';

  // status and empty states
  static const String inbox = '$_folder/inbox.svg';
  static const String searchX = '$_folder/search-x.svg';
  static const String fileQuestion = '$_folder/file-question.svg';
  static const String circleCheck = '$_folder/circle-check.svg';
  static const String circleAlert = '$_folder/circle-alert.svg';
  static const String triangleAlert = '$_folder/triangle-alert.svg';
  static const String info = '$_folder/info.svg';
  static const String circleHelp = '$_folder/circle-help.svg';
  static const String loaderCircle = '$_folder/loader-circle.svg';
  static const String bell = '$_folder/bell.svg';

  // appearance
  static const String settings = '$_folder/settings.svg';
  static const String sun = '$_folder/sun.svg';
  static const String moon = '$_folder/moon.svg';
  static const String monitor = '$_folder/monitor.svg';
  static const String globe = '$_folder/globe.svg';
  static const String languages = '$_folder/languages.svg';
  static const String palette = '$_folder/palette.svg';
  static const String smartphone = '$_folder/smartphone.svg';
  static const String timer = '$_folder/timer.svg';

  // editor and files
  static const String bold = '$_folder/bold.svg';
  static const String italic = '$_folder/italic.svg';
  static const String heading = '$_folder/heading.svg';
  static const String listOrdered = '$_folder/list-ordered.svg';
  static const String link2 = '$_folder/link-2.svg';
  static const String externalLink = '$_folder/external-link.svg';
  static const String gripVertical = '$_folder/grip-vertical.svg';
  static const String fileImage = '$_folder/file-image.svg';
  static const String listFilter = '$_folder/list-filter.svg';
  static const String calendarDays = '$_folder/calendar-days.svg';

  /// Icons that point along the reading direction and flip in right-to-left.
  static const Set<String> mirroredInRtl = {
    arrowLeft,
    arrowRight,
    chevronLeft,
    chevronRight,
    delete,
    logOut,
  };

  static const List<String> all = [
    award,
    fileText,
    zap,
    target,
    bookOpen,
    house,
    plus,
    slidersVertical,
    chevronLeft,
    chevronRight,
    chevronUp,
    chevronDown,
    arrowLeft,
    arrowRight,
    x,
    ellipsis,
    search,
    list,
    layoutGrid,
    pencil,
    trash2,
    check,
    copy,
    save,
    download,
    upload,
    share2,
    filter,
    arrowUpDown,
    link,
    paperclip,
    lock,
    fingerprint,
    delete,
    shieldCheck,
    key,
    eye,
    eyeOff,
    scanFace,
    logOut,
    calendar,
    clock,
    tag,
    star,
    starFilled,
    bookmark,
    image,
    file,
    folder,
    user,
    heart,
    lightbulb,
    flag,
    trophy,
    graduationCap,
    notebookPen,
    history,
    rotateCcw,
    inbox,
    searchX,
    fileQuestion,
    circleCheck,
    circleAlert,
    triangleAlert,
    info,
    circleHelp,
    loaderCircle,
    bell,
    settings,
    sun,
    moon,
    monitor,
    globe,
    languages,
    palette,
    smartphone,
    timer,
    bold,
    italic,
    heading,
    listOrdered,
    link2,
    externalLink,
    gripVertical,
    fileImage,
    listFilter,
    calendarDays,
  ];
}
