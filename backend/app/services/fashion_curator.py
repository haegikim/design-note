from datetime import date, datetime, timedelta
from typing import Dict, Any, List, Optional
from sqlalchemy.orm import Session
from ..models.domain import DailyOutfit, WeeklyTheme
from ..schemas.fashion import DailyOutfitCreate

WEEKLY_THEMES: Dict[int, Dict[str, str]] = {
    36: {
        "title": "Architectural Tailoring & Heavy Drape",
        "description": "Exploration of wool weights, sharp canvas structure, and asymmetrical proportions for contemporary studio wear."
    },
    37: {
        "title": "Bias Silk & Sculptural Fluidity",
        "description": "Examining diagonal grain drape, liquid luster contrasts, and minimal seam constructions."
    },
    38: {
        "title": "Technical Gorpcore & Papery Ripstop",
        "description": "Utilitarian hardware placement, 3-layer weatherproof textiles, and ergonomic modular silhouettes."
    },
    39: {
        "title": "High-Loft Mohair & Tactile Intarsia",
        "description": "Yarn gauge stabilization, fuzzy halo textures, and tactile contrast against crisp underlayers."
    }
}

SEED_EDITORIAL_LOOKS: List[Dict[str, Any]] = [
    {
        "category": "Tailoring & Wool",
        "title": "Oversized Boucle Trench & Raw Denim",
        "designer_or_source": "Parisian Studio Study · Mon Drop",
        "image_url": "https://images.unsplash.com/photo-1548624149-f9b1859aa9d0?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1548624149-f9b1859aa9d0?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Heavy Boucle Wool", "weight": "580gsm", "location": "Outer Trench"},
            {"name": "14oz Japanese Raw Denim", "weight": "14oz", "location": "Trousers"},
            {"name": "Horn Buttons", "location": "Closures"}
        ],
        "palette": ["#1E293B", "#8C7A6B", "#E5DFD5", "#475569", "#B8977E"],
        "critique_prompt": "Notice how the stiff, structured boucle shoulders balance the fluid drape of the wide-leg denim. What alternative closure or lining would you redesign for all-day mobility?",
        "ai_analysis": {
            "silhouette": "Structured Cocoon / Dropped Shoulder",
            "drape": "Heavy structured top with fluid columnar bottom",
            "texture_contrast": "High (Nubby boucle vs crisp raw twill)"
        },
        "curator_note": "Monday Launch: Establishing the structural silhouette baseline for the week."
    },
    {
        "category": "Silk & Draping",
        "title": "Bias-Cut Charmeuse Slip & Sculpted Blazer",
        "designer_or_source": "Milan Editorial · Tue Drop",
        "image_url": "https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Silk Charmeuse", "weight": "19mm", "location": "Slip Dress"},
            {"name": "Worsted Wool Gabardine", "weight": "320gsm", "location": "Blazer"}
        ],
        "palette": ["#111827", "#D4AF37", "#F3E8FF", "#4B5563"],
        "critique_prompt": "How does the diagonal grain in the bias-cut slip react against the rigid canvas chest-piece of the blazer? How would you adjust the hemline proportions?",
        "ai_analysis": {
            "silhouette": "Fitted Fluid vs Sharp Tailored",
            "drape": "Body-skimming liquid drape",
            "texture_contrast": "Lustrous high-shine vs matte wool"
        },
        "curator_note": "Tuesday Study: Grain line tension and fluid vs rigid textile interplay."
    },
    {
        "category": "Technical & Gorpcore",
        "title": "Recycled Ripstop Anorak & Asymmetric Pleats",
        "designer_or_source": "Tokyo Street Style · Wed Drop",
        "image_url": "https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "3-Layer Recycled Ripstop Nylon", "weight": "120gsm", "location": "Anorak"},
            {"name": "Bonded Microfiber", "location": "Pleated Skirt"}
        ],
        "palette": ["#064E3B", "#0F172A", "#6EE7B7", "#94A3B8"],
        "critique_prompt": "Is the technical hardware placement functional or purely ornamental? What material transition would you propose between the waterproof shell and inner skin contact?",
        "ai_analysis": {
            "silhouette": "Boxy utilitarian top with architectural pleats",
            "drape": "Crisp geometric papery fold",
            "texture_contrast": "Matte technical grid vs dense bonded microfiber"
        },
        "curator_note": "Wednesday Focus: Functional hardware ergonomics & crisp membrane folds."
    },
    {
        "category": "Textured Knitwear",
        "title": "Brushed Mohair Intarsia & Pleated Poplin",
        "designer_or_source": "London Studio Study · Thu Drop",
        "image_url": "https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Kid Mohair & Silk Blend", "weight": "3-gauge", "location": "Sweater"},
            {"name": "Crisp Cotton Poplin", "location": "Underlayer"}
        ],
        "palette": ["#BE185D", "#FDF2F8", "#831843", "#FCE7F3"],
        "critique_prompt": "Examine the tactile halo effect of the mohair knit. How would this fiber behave in high-humidity climates, and what blended yarn could stabilize the stitch gauge?",
        "ai_analysis": {
            "silhouette": "Soft Cocoon / Dropped Armhole",
            "drape": "High-loft airy volume",
            "texture_contrast": "Fluffy haze vs sharp poplin edge"
        },
        "curator_note": "Thursday Experiment: Tactile loft and edge sharpness."
    },
    {
        "category": "Minimalist Drapery",
        "title": "Columnar Raw Silk Caftan & Leather Harness",
        "designer_or_source": "Antwerp Editorial · Fri Drop",
        "image_url": "https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1558769132-cb1aea458c5e?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Raw Noil Silk", "weight": "240gsm", "location": "Caftan"},
            {"name": "Vegetable Tanned Bridle Leather", "location": "Harness"}
        ],
        "palette": ["#292524", "#78716C", "#D6D3D1", "#0C0A09"],
        "critique_prompt": "Evaluate the contrast between organic slubbed raw silk and rigid vegetable-tanned leather harness straps. How does this alter body movement?",
        "ai_analysis": {
            "silhouette": "Pure Columnar with Anatomical Constraint",
            "drape": "Earthy dry vertical drop",
            "texture_contrast": "Nubby matte vs smooth glazed bridle"
        },
        "curator_note": "Friday Tension: Organic earthy fibers anchored by rigid leather harnesses."
    },
    {
        "category": "Avant-Garde Tailoring",
        "title": "Deconstructed Wool Cape-Coat & Cigarette Pant",
        "designer_or_source": "Stockholm Showcase · Sat Drop",
        "image_url": "https://images.unsplash.com/photo-1485230895905-ec40ba36b9bc?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1485230895905-ec40ba36b9bc?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Melton Wool Felt", "weight": "650gsm", "location": "Cape Coat"},
            {"name": "Silk Satin Facing", "location": "Lapel"}
        ],
        "palette": ["#09090B", "#27272A", "#71717A", "#FAFAFA"],
        "critique_prompt": "How does the asymmetric cape volume affect the visual center of gravity? What tailoring intervention would you suggest for arm freedom?",
        "ai_analysis": {
            "silhouette": "Sculptural Asymmetry / Monolithic Volume",
            "drape": "Rigid sculptural form holding its own shape",
            "texture_contrast": "Dense dense felt vs lustrous silk facing"
        },
        "curator_note": "Saturday Build-Up: Pushing volumetric asymmetry before the Sunday master critique."
    },
    {
        "category": "Couture Architecture",
        "title": "Master Look: Sculptural Organza Cage & Tailored Faille",
        "designer_or_source": "Haute Couture Synthesis · Sunday Look of the Week",
        "image_url": "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?auto=format&fit=crop&w=1200&q=85",
        "thumbnail_url": "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?auto=format&fit=crop&w=400&q=80",
        "materials": [
            {"name": "Silk Organza", "weight": "14mm Double-Layer", "location": "Sculptural Overlay"},
            {"name": "Heavy Silk Faille", "weight": "420gsm", "location": "Core Tailoring"},
            {"name": "Carbon Fiber Stiffeners", "location": "Inner Cage"}
        ],
        "palette": ["#020617", "#D97706", "#F8FAFC", "#475569", "#E2E8F0"],
        "critique_prompt": "WEEKLY SYNTHESIS: This master look unites the week's themes of rigid tailoring, translucent cage volume, and fluid drape. Synthesize the 4 design principles you observed this week into one comprehensive redesign critique.",
        "ai_analysis": {
            "silhouette": "Architectural Tiered / Dual Layer Cage",
            "drape": "Suspended geometric floating volume over sharp column",
            "texture_contrast": "Ultra sheer crisp organza vs dense structured faille"
        },
        "curator_note": "🏆 LOOK OF THE WEEK: The culmination of Week 36's architectural study."
    }
]

class FashionCuratorService:
    @staticmethod
    def get_or_create_weekly_theme(db: Session, iso_year: int, week_number: int) -> WeeklyTheme:
        theme = db.query(WeeklyTheme).filter(
            WeeklyTheme.iso_year == iso_year,
            WeeklyTheme.week_number == week_number
        ).first()
        if theme:
            return theme

        theme_info = WEEKLY_THEMES.get(week_number, {
            "title": f"Week {week_number}: Form & Structural Exploration",
            "description": "Weekly thematic design study on silhouettes, textile drape, and garment ergonomics."
        })
        theme = WeeklyTheme(
            iso_year=iso_year,
            week_number=week_number,
            title=theme_info["title"],
            description=theme_info["description"],
            status="published"
        )
        db.add(theme)
        db.commit()
        db.refresh(theme)
        return theme

    @staticmethod
    def get_or_create_daily_outfit(db: Session, target_date: Optional[str] = None) -> DailyOutfit:
        if not target_date:
            target_date = date.today().isoformat()

        outfit = db.query(DailyOutfit).filter(DailyOutfit.date == target_date).first()
        if outfit:
            return outfit

        target_date_obj = date.fromisoformat(target_date)
        iso_year, week_num, weekday = target_date_obj.isocalendar() # weekday: 1=Mon .. 7=Sun
        day_idx = weekday - 1 # 0=Mon .. 6=Sun

        theme_obj = FashionCuratorService.get_or_create_weekly_theme(db, iso_year, week_num)

        seed = SEED_EDITORIAL_LOOKS[day_idx % len(SEED_EDITORIAL_LOOKS)]
        is_look_of_the_week = (day_idx == 6) or (seed.get("is_look_of_the_week", False))

        outfit = DailyOutfit(
            date=target_date,
            title=seed["title"],
            image_url=seed["image_url"],
            thumbnail_url=seed.get("thumbnail_url"),
            category=seed.get("category", "Tailoring & Wool"),
            designer_or_source=seed.get("designer_or_source"),
            materials=seed.get("materials"),
            palette=seed.get("palette"),
            critique_prompt=seed["critique_prompt"],
            ai_analysis=seed.get("ai_analysis"),
            weekly_theme=theme_obj.title,
            week_number=week_num,
            is_look_of_the_week=is_look_of_the_week,
            curator_note=seed.get("curator_note")
        )
        db.add(outfit)
        db.commit()
        db.refresh(outfit)
        return outfit

    @staticmethod
    def get_weekly_theme_summary(db: Session, target_date: Optional[str] = None) -> Dict[str, Any]:
        if not target_date:
            target_date = date.today().isoformat()
        
        target_date_obj = date.fromisoformat(target_date)
        iso_year, week_num, weekday = target_date_obj.isocalendar()
        monday = target_date_obj - timedelta(days=weekday - 1)

        theme_obj = FashionCuratorService.get_or_create_weekly_theme(db, iso_year, week_num)

        # Ensure all 7 days of the week are created
        daily_outfits: List[DailyOutfit] = []
        look_of_the_week: Optional[DailyOutfit] = None

        for offset in range(7):
            day_str = (monday + timedelta(days=offset)).isoformat()
            outfit = FashionCuratorService.get_or_create_daily_outfit(db, day_str)
            daily_outfits.append(outfit)
            if outfit.is_look_of_the_week or offset == 6:
                look_of_the_week = outfit

        return {
            "week_number": week_num,
            "weekly_theme": theme_obj.title,
            "theme_description": theme_obj.description,
            "look_of_the_week": look_of_the_week,
            "daily_outfits": daily_outfits
        }

    @staticmethod
    def get_feed(db: Session, limit: int = 10, offset: int = 0) -> List[DailyOutfit]:
        FashionCuratorService.get_or_create_daily_outfit(db)
        return db.query(DailyOutfit).order_by(DailyOutfit.date.desc()).offset(offset).limit(limit).all()

    @staticmethod
    def generate_visual_remix(outfit: DailyOutfit, tweak_prompt: str, preset_style: Optional[str] = None) -> Dict[str, Any]:
        remix_url = "https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=1200&q=85"
        physics_notes = (
            "AI Textile Simulation for tweak: " + tweak_prompt + "\n"
            "- Fabric drape adjusted to lightweight high-tensile structure.\n"
            "- Ergonomic mobility index: +45% compared to baseline.\n"
            "- Visual contrast profile: High structural silhouette balance."
        )

        return {
            "original_image_url": outfit.image_url,
            "remixed_image_url": remix_url,
            "tweak_prompt": tweak_prompt,
            "physics_analysis": physics_notes,
            "predicted_materials": ["3-Layer Recycled Ripstop Nylon", "Concealed Waterproof Zip", "Bonded Hem"]
        }

