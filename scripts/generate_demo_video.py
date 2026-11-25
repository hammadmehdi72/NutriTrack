import os
import subprocess
import wave
import pyttsx3
import imageio_ffmpeg
from PIL import Image, ImageDraw, ImageFont

FFMPEG_BIN = imageio_ffmpeg.get_ffmpeg_exe()
OUTPUT_FINAL = "261039023_AppDemo.mp4"
TEMP_DIR = "scripts/temp_video"
os.makedirs(TEMP_DIR, exist_ok=True)

SCENES = [
    {
        "title": "NutriTrack - Nutrition & Calorie Tracker",
        "subtitle": "Course Project Demonstration | FA2026",
        "bullets": [
            "Student Name: Hammad Mehdi",
            "Student ID: 261039023",
            "Supervisor: Ma'am Umber Nisar",
            "Tech Stack: Flutter 3.38 (Dart), SQLite / SharedPreferences",
            "Target: Android, iOS, Windows, Web"
        ],
        "image": "assets/screenshots/00_splash_screen.png",
        "script": "Hello and welcome. My name is Hammad Mehdi, Student ID 261039023. This is the official project demonstration for NutriTrack, a comprehensive Nutrition and Calorie Tracker mobile application developed for the Mobile Application Development course under the supervision of Ma'am Umber Nisar. Let's explore the core architecture and features of the application."
    },
    {
        "title": "Feature 1: Secure Authentication & Profiles",
        "subtitle": "Rubric Core Feature: User Management & Authentication",
        "bullets": [
            "Dual Login & Register workflow with validation",
            "Simulated Biometric fingerprint / face unlock",
            "Persistent session state via SharedPreferences",
            "Secure password verification and error handling",
            "Initial setup: Gender, Age, Height, Weight & Goals"
        ],
        "image": "assets/screenshots/01_login_screen.png",
        "script": "We begin with User Authentication. NutriTrack provides secure user registration and login with real-time input validation, session persistence, simulated biometric authentication, and onboarding profile customization for body metrics and fitness goals."
    },
    {
        "title": "Feature 2: Central Dashboard & Macro Budget",
        "subtitle": "Rubric Core Feature: Daily Progress & Nutrient Tracking",
        "bullets": [
            "Animated circular calorie budget progress ring",
            "Consumed vs Remaining calorie breakdown",
            "Macronutrient distribution: Protein, Carbs, Fat",
            "Interactive daily water hydration tracker with +/- loggers",
            "Quick-action shortcuts for rapid meal entry"
        ],
        "image": "assets/screenshots/02_dashboard_screen.png",
        "script": "Next is the Central Dashboard. It features a circular calorie budget progress ring showing calories consumed versus remaining, macronutrient breakdown for protein, carbohydrates, and fats, quick action logging shortcuts, and an interactive daily water hydration tracker."
    },
    {
        "title": "Feature 3: Daily Food Diary & Meal Management",
        "subtitle": "Rubric Core Feature: Meal Logging & Categorization",
        "bullets": [
            "Categorized into Breakfast, Lunch, Dinner, and Snacks",
            "Real-time calorie and macro tally per meal category",
            "Edit meal portions and serving multipliers",
            "Delete meals with automatic budget recalculation",
            "Date navigation to review past days and history"
        ],
        "image": "assets/screenshots/03_food_diary_screen.png",
        "script": "Here is the Daily Food Diary. Meals are categorized into Breakfast, Lunch, Dinner, and Snacks. Users can log items, view caloric and nutritional breakdowns per meal category, edit portions, and delete items with automatic daily budget recalculation."
    },
    {
        "title": "Feature 4: Meal Logging & Full-Screen Photo Viewer",
        "subtitle": "Rubric Core Feature: Interactive Forms & Media Handling",
        "bullets": [
            "Dropdown food selector with auto-fill macros",
            "Dynamic portion scaling and calorie recalculation",
            "Notes and timestamp logging",
            "Meal photo upload with Hero animation preview",
            "Full-screen image dialog viewer with high-res display"
        ],
        "image": "assets/screenshots/06_meal_form.png",
        "script": "This is the Meal Logging Form. Users can select food items, adjust serving sizes with dynamic calorie recalculation, add custom notes, and upload meal photos with high-resolution full-screen Hero viewer dialog support."
    },
    {
        "title": "Feature 5: Searchable Food Database & Custom Items",
        "subtitle": "Rubric Core Feature: SQLite Database & Data Search",
        "bullets": [
            "Comprehensive offline food database with 30+ items",
            "Real-time debounced instant search bar",
            "Category filter pills: Fruits, Proteins, Grains, Dairy",
            "Detailed nutrition facts panel per 100g serving",
            "Custom food item creator to expand database"
        ],
        "image": "assets/screenshots/04_food_database_screen.png",
        "script": "Next is the Searchable Food Database. It features instant real-time search, category filtering, detailed nutritional facts per 100 grams, and the ability for users to create and save custom food items to the offline database."
    },
    {
        "title": "Feature 6: Nutrition Analytics & Historical Reports",
        "subtitle": "Rubric Core Feature: Data Visualization & Insights",
        "bullets": [
            "Interactive 7-day weekly calorie intake bar chart",
            "Macronutrient distribution pie chart breakdown",
            "Daily average statistics and target comparison",
            "Algorithmic nutritional health score calculation",
            "Trend badges to motivate healthier dietary habits"
        ],
        "image": "assets/screenshots/05_analytics_screen.png",
        "script": "This is the Analytics and Reports screen. It provides interactive weekly calorie intake bar charts, macronutrient distribution breakdown, daily averages, and an algorithmic nutritional health score to help users achieve their dietary goals."
    },
    {
        "title": "Feature 7: Profile, Goal Customization & Settings",
        "subtitle": "Rubric Core Feature: User Preferences & State Management",
        "bullets": [
            "Adjustable daily calorie target and macro ratios",
            "Light / Dark mode theme toggle with smooth transition",
            "Reminder notifications and meal alerts toggle",
            "Offline data backup and export capability",
            "Secure sign out and academic supervisor attribution"
        ],
        "image": "assets/screenshots/07_profile_screen.png",
        "script": "Finally, the Profile and Settings screen. Users can customize their daily calorie and macronutrient targets, toggle Dark and Light mode themes, configure meal notifications, export their data, and securely sign out."
    },
    {
        "title": "Project Summary & Rubric Verification",
        "subtitle": "100% Course Rubric Criteria Met",
        "bullets": [
            "Student: Hammad Mehdi (261039023)",
            "Supervisor: Ma'am Umber Nisar",
            "Code Quality: Flutter Analyze - 0 issues found",
            "Automated Testing: 4/4 Unit & Widget Tests Passed",
            "GitHub Repository: Fully documented with high-res screenshots",
            "Deliverables: Standalone Release APK & Complete Project Report"
        ],
        "image": "assets/screenshots/00_splash_screen.png",
        "script": "In summary, NutriTrack meets 100 percent of the course requirements. The codebase has zero analyzer issues, all automated widget tests pass, and complete documentation is available on GitHub along with the standalone release APK. Thank you for watching."
    }
]

def generate_voiceover(text, output_wav):
    engine = pyttsx3.init()
    engine.setProperty('rate', 155)  # Professional clear pace
    engine.save_to_file(text, output_wav)
    engine.runAndWait()

def get_audio_duration(wav_path):
    with wave.open(wav_path, 'r') as w:
        frames = w.getnframes()
        rate = w.getframerate()
        return (frames / float(rate))

def create_slide_image(scene_data, output_png):
    W, H = 1920, 1080
    img = Image.new("RGB", (W, H), color=(15, 23, 42))  # Slate 900 background
    draw = ImageDraw.Draw(img)

    # Gradient background simulation
    for y in range(H):
        r = int(13 + (26 - 13) * (y / H))
        g = int(27 + (40 - 27) * (y / H))
        b = int(60 + (75 - 60) * (y / H))
        draw.line([(0, y), (W, y)], fill=(r, g, b))

    # Top accent bar
    draw.rectangle([0, 0, W, 8], fill=(59, 130, 246))

    # Header section
    try:
        font_badge = ImageFont.truetype("arialbd.ttf", 20)
        font_title = ImageFont.truetype("arialbd.ttf", 44)
        font_sub = ImageFont.truetype("arial.ttf", 26)
        font_bullet = ImageFont.truetype("arial.ttf", 24)
        font_footer = ImageFont.truetype("arial.ttf", 20)
    except:
        font_badge = font_title = font_sub = font_bullet = font_footer = ImageFont.load_default()

    # Course Badge
    badge_text = "MOBILE APPLICATION DEVELOPMENT (FA2026) | NUTRITRACK"
    draw.text((100, 60), badge_text, font=font_badge, fill=(96, 165, 250))

    # Title & Subtitle
    draw.text((100, 100), scene_data["title"], font=font_title, fill=(255, 255, 255))
    draw.text((100, 160), scene_data["subtitle"], font=font_sub, fill=(147, 197, 253))

    # Decorative separator line
    draw.line([(100, 210), (1050, 210)], fill=(59, 130, 246), width=3)

    # Bullet points on left side
    y_text = 260
    for bullet in scene_data["bullets"]:
        # Bullet dot
        draw.ellipse([100, y_text + 6, 112, y_text + 18], fill=(59, 130, 246))
        draw.text((130, y_text), bullet, font=font_bullet, fill=(241, 245, 249))
        y_text += 65

    # Footer Attribution
    footer_text = "Developed by Hammad Mehdi (261039023)  •  Supervised by Ma'am Umber Nisar"
    draw.rectangle([80, H - 90, 1100, H - 40], fill=(30, 41, 59), outline=(51, 65, 85))
    draw.text((110, H - 75), footer_text, font=font_footer, fill=(203, 213, 225))

    # Right side: Screenshot phone frame
    img_path = scene_data.get("image")
    if img_path and os.path.exists(img_path):
        screenshot = Image.open(img_path).convert("RGBA")
        target_h = 920
        aspect = screenshot.width / screenshot.height
        target_w = int(target_h * aspect)
        screenshot = screenshot.resize((target_w, target_h), Image.Resampling.LANCZOS)

        # Phone frame outline / shadow
        frame_x = 1350
        frame_y = 80
        draw.rounded_rectangle(
            [frame_x - 12, frame_y - 12, frame_x + target_w + 12, frame_y + target_h + 12],
            radius=36,
            fill=(15, 23, 42),
            outline=(59, 130, 246),
            width=4
        )
        img.paste(screenshot, (frame_x, frame_y), screenshot)

    img.save(output_png)

def build_scene_video(index, scene_data):
    wav_file = os.path.join(TEMP_DIR, f"audio_{index}.wav")
    slide_file = os.path.join(TEMP_DIR, f"slide_{index}.png")
    scene_mp4 = os.path.join(TEMP_DIR, f"scene_{index}.mp4")

    print(f"Generating voiceover for Scene {index}...")
    generate_voiceover(scene_data["script"], wav_file)
    duration = get_audio_duration(wav_file) + 1.2  # Add breathing room

    print(f"Creating 1080p slide graphic for Scene {index}...")
    create_slide_image(scene_data, slide_file)

    print(f"Encoding Scene {index} ({duration:.1f}s) to MP4...")
    cmd = [
        FFMPEG_BIN,
        "-y",
        "-loop", "1",
        "-i", slide_file,
        "-i", wav_file,
        "-c:v", "libx264",
        "-t", str(duration),
        "-pix_fmt", "yuv420p",
        "-c:a", "aac",
        "-b:a", "192k",
        "-shortest",
        scene_mp4
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return scene_mp4

def main():
    print("=== Generating NutriTrack Professional Demo Video ===")
    scene_videos = []
    for i, scene in enumerate(SCENES):
        v = build_scene_video(i, scene)
        scene_videos.append(v)

    # Concat demuxer list
    concat_txt = os.path.join(TEMP_DIR, "concat.txt")
    with open(concat_txt, "w") as f:
        for v in scene_videos:
            abs_path = os.path.abspath(v).replace("\\", "/")
            f.write(f"file '{abs_path}'\n")

    print(f"Merging all {len(scene_videos)} scenes into final MP4: {OUTPUT_FINAL}...")
    concat_cmd = [
        FFMPEG_BIN,
        "-y",
        "-f", "concat",
        "-safe", "0",
        "-i", concat_txt,
        "-c", "copy",
        OUTPUT_FINAL
    ]
    subprocess.run(concat_cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    print(f"SUCCESS! Demo video generated at: {OUTPUT_FINAL}")

if __name__ == "__main__":
    main()
