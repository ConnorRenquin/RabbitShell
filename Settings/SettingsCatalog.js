.pragma library

// Presentation metadata is independent of the persisted setting keys.
var metadata = {
    fontFamily: { category: "appearance", section: "Typography", label: "Font family", order: 10 },
    textSize: { category: "appearance", section: "Typography", label: "Base text size", unit: "pt", minimum: 6, maximum: 32, order: 20 },
    radius: { category: "appearance", section: "Shape", label: "Corner radius", unit: "px", minimum: 0, maximum: 40, order: 30 },
    barPosition: { category: "shell", section: "Bar", label: "Place bar at the top", order: 10 },
    barBackground: { category: "shell", section: "Bar", label: "Show bar background", order: 20 },
    toplevelLabel: { category: "shell", section: "Bar", label: "Window label", order: 30 },
    militaryTime: { category: "shell", section: "Clock", label: "Use 24-hour time", order: 40 },
    offsetScreenAppLauncher: { category: "shell", section: "Launcher", label: "Offset launcher", order: 50 },
    centerScreenAppLauncher: { category: "shell", section: "Launcher", label: "Center launcher", order: 60 },
    vimModeEnabled: { category: "behavior", section: "Keyboard", label: "Vim-style navigation", order: 10 },
    clipboardLimit: { category: "capture", section: "Clipboard", label: "History limit", unit: "items", minimum: 1, maximum: 10000, order: 10 },
    screenCaptureTargetMode: { category: "capture", section: "Screenshots", label: "Default capture target", order: 20 },
    screenCaptureMode: { category: "capture", section: "Screenshots", label: "After capture", order: 30 },
    screenCaptureDelay: { category: "capture", section: "Screenshots", label: "Capture delay", unit: "seconds", order: 40 },
    screenCaptureDrawingTool: { category: "capture", section: "Annotation", label: "Default drawing tool", order: 50 },
    screenCapturePaintColor: { category: "capture", section: "Annotation", label: "Drawing color", order: 60 },
    soundEffectsEnabled: { category: "audio", section: "Shell sounds", label: "Play sound effects", order: 10 },
    soundEffectsVolume: { category: "audio", section: "Shell sounds", label: "Sound effect volume", unit: "%", minimum: 0, maximum: 100, order: 20 },
    inhibitIdle: { category: "power", section: "Idle behavior", label: "Prevent idle lock and suspend", order: 10 },
    lockTimeout: { category: "power", section: "Idle behavior", label: "Lock after inactivity", unit: "seconds", minimum: 1, maximum: 86400, order: 20 },
    suspendTimeout: { category: "power", section: "Idle behavior", label: "Suspend after locking", description: "Additional time after the screen locks.", unit: "seconds", minimum: 1, maximum: 86400, order: 30 },
    wallpaperDirectory: { category: "wallpaper", label: "Wallpaper folder" },
    wallpaperTransition: { category: "wallpaper", section: "Transitions", label: "Transition", order: 10 },
    wallpaperTransitionDuration: { category: "wallpaper", section: "Transitions", label: "Duration", unit: "seconds", minimum: 1, maximum: 10, order: 20 },
    matugenContrast: { category: "generation", section: "Palette", label: "Contrast", order: 10 },
    matugenDominantColor: { category: "generation", section: "Palette", label: "Source color index", order: 20 },
    matugenResize: { category: "generation", section: "Palette", label: "Resampling", order: 30 },
    matugenType: { category: "generation", section: "Palette", label: "Color scheme", order: 40 },
    matugenDarkMode: { category: "generation", section: "Palette", label: "Dark mode", order: 50 }
};

var definitions = [
    { name: "wallpaperDirectory", value: "/home" },
    { name: "wallpaperTransition", value: "fade", options: ["fade", "wipe", "grow", "outer", "center", "simple"] },
    { name: "wallpaperTransitionDuration", value: 5 },
    { name: "matugenContrast", value: "0", options: ["-1", "0", "1"] },
    { name: "matugenDominantColor", value: "1", options: ["0", "1", "2", "3", "4"] },
    { name: "matugenResize", value: "triangle", options: ["nearest", "triangle", "catmull-rom", "gaussian", "lanczos3"] },
    { name: "matugenType", value: "scheme-tonal-spot", options: ["scheme-content", "scheme-expressive", "scheme-fidelity", "scheme-fruit-salad", "scheme-monochrome", "scheme-neutral", "scheme-rainbow", "scheme-tonal-spot", "scheme-vibrant"] },
    { name: "matugenDarkMode", value: true }
];
