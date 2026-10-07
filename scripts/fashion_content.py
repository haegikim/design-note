#!/usr/bin/python3.10
"""
Fashion Content Management CLI
Manage weekly themes and curated daily editorial looks.
"""

import sys
import os
import argparse
import json
from datetime import date, timedelta
from pathlib import Path

# Ensure backend modules can be imported
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from backend.app.db.session import SessionLocal, Base, engine
from backend.app.models.domain import WeeklyTheme, DailyOutfit
from backend.app.services.fashion_curator import FashionCuratorService, WEEKLY_THEMES, SEED_EDITORIAL_LOOKS


def cmd_list_themes(args):
    db = SessionLocal()
    try:
        query = db.query(WeeklyTheme)
        if args.year:
            query = query.filter(WeeklyTheme.iso_year == args.year)
        themes = query.order_by(WeeklyTheme.iso_year, WeeklyTheme.week_number).all()

        if not themes:
            print(f"No weekly themes found{' for ' + str(args.year) if args.year else ''}.")
            return

        print(f"{'Year':<6} {'Week':<6} {'Status':<10} {'Title':<40} {'Description'}")
        print("-" * 100)
        for t in themes:
            print(f"{t.iso_year:<6} {t.week_number:<6} {t.status:<10} {t.title:<40} {t.description[:60]}")
    finally:
        db.close()


def cmd_set_theme(args):
    db = SessionLocal()
    try:
        theme = db.query(WeeklyTheme).filter(
            WeeklyTheme.iso_year == args.year,
            WeeklyTheme.week_number == args.week
        ).first()

        if theme:
            theme.title = args.title
            theme.description = args.description
            if args.status:
                theme.status = args.status
            print(f"Updated theme for Year {args.year}, Week {args.week}: {theme.title}")
        else:
            theme = WeeklyTheme(
                iso_year=args.year,
                week_number=args.week,
                title=args.title,
                description=args.description,
                status=args.status or "published"
            )
            db.add(theme)
            print(f"Created theme for Year {args.year}, Week {args.week}: {theme.title}")

        db.commit()
    finally:
        db.close()


def cmd_list_looks(args):
    db = SessionLocal()
    try:
        query = db.query(DailyOutfit)
        if args.start:
            query = query.filter(DailyOutfit.date >= args.start)
        if args.end:
            query = query.filter(DailyOutfit.date <= args.end)
        looks = query.order_by(DailyOutfit.date).all()

        if not looks:
            print("No daily looks found.")
            return

        print(f"{'Date':<12} {'LotW':<5} {'Week':<5} {'Category':<22} {'Title':<35} {'Image URL'}")
        print("-" * 110)
        for look in looks:
            lotw = "★" if look.is_look_of_the_week else " "
            print(f"{look.date:<12} {lotw:<5} {look.week_number or '-':<5} {look.category[:20]:<22} {look.title[:32]:<35} {look.image_url[:40]}...")
    finally:
        db.close()


def cmd_schedule_look(args):
    db = SessionLocal()
    try:
        target_date_obj = date.fromisoformat(args.date)
        iso_year, week_num, weekday = target_date_obj.isocalendar()

        theme_obj = FashionCuratorService.get_or_create_weekly_theme(db, iso_year, week_num)

        look = db.query(DailyOutfit).filter(DailyOutfit.date == args.date).first()
        if look:
            look.title = args.title
            look.image_url = args.image_url
            if args.thumbnail_url:
                look.thumbnail_url = args.thumbnail_url
            if args.category:
                look.category = args.category
            if args.designer:
                look.designer_or_source = args.designer
            look.critique_prompt = args.prompt
            if args.look_of_the_week is not None:
                look.is_look_of_the_week = args.look_of_the_week
            look.weekly_theme = theme_obj.title
            look.week_number = week_num
            print(f"Updated look for {args.date}: {look.title}")
        else:
            materials = json.loads(args.materials) if args.materials else None
            palette = json.loads(args.palette) if args.palette else None
            look = DailyOutfit(
                date=args.date,
                title=args.title,
                image_url=args.image_url,
                thumbnail_url=args.thumbnail_url,
                category=args.category or "Tailoring & Wool",
                designer_or_source=args.designer,
                materials=materials,
                palette=palette,
                critique_prompt=args.prompt,
                weekly_theme=theme_obj.title,
                week_number=week_num,
                is_look_of_the_week=bool(args.look_of_the_week),
            )
            db.add(look)
            print(f"Scheduled look for {args.date}: {look.title}")

        db.commit()
    finally:
        db.close()


def cmd_seed_defaults(args):
    db = SessionLocal()
    try:
        year = args.year or 2026
        # Seed weekly themes
        for week_num, data in WEEKLY_THEMES.items():
            FashionCuratorService.get_or_create_weekly_theme(db, year, week_num)
        print(f"Seeded {len(WEEKLY_THEMES)} weekly themes for year {year}.")

        # Seed current week's looks if requested
        if args.current_week:
            today = date.today()
            FashionCuratorService.get_weekly_theme_summary(db, today.isoformat())
            print(f"Pre-populated full weekly capsule for today ({today.isoformat()}).")
    finally:
        db.close()


def main():
    parser = argparse.ArgumentParser(description="Fashion Content Management CLI")
    subparsers = parser.add_subparsers(dest="command", required=True)

    # list-themes
    p_lt = subparsers.add_parser("list-themes", help="List configured weekly themes")
    p_lt.add_argument("--year", type=int, help="Filter by ISO year")

    # set-theme
    p_st = subparsers.add_parser("set-theme", help="Create or update a weekly theme")
    p_st.add_argument("--year", type=int, required=True, help="ISO Year (e.g. 2026)")
    p_st.add_argument("--week", type=int, required=True, help="ISO Week Number (1-53)")
    p_st.add_argument("--title", type=str, required=True, help="Weekly theme title")
    p_st.add_argument("--description", type=str, required=True, help="Weekly theme description")
    p_st.add_argument("--status", choices=["draft", "published", "archived"], default="published")

    # list-looks
    p_ll = subparsers.add_parser("list-looks", help="List scheduled daily outfits")
    p_ll.add_argument("--start", type=str, help="Start date (YYYY-MM-DD)")
    p_ll.add_argument("--end", type=str, help="End date (YYYY-MM-DD)")

    # schedule-look
    p_sl = subparsers.add_parser("schedule-look", help="Schedule an editorial look for a specific date")
    p_sl.add_argument("--date", type=str, required=True, help="Date in YYYY-MM-DD format")
    p_sl.add_argument("--title", type=str, required=True, help="Look title")
    p_sl.add_argument("--image-url", type=str, required=True, help="High resolution image URL")
    p_sl.add_argument("--thumbnail-url", type=str, help="Thumbnail URL")
    p_sl.add_argument("--prompt", type=str, required=True, help="Design spark critique prompt")
    p_sl.add_argument("--category", type=str, help="Fashion category")
    p_sl.add_argument("--designer", type=str, help="Designer or studio attribution")
    p_sl.add_argument("--materials", type=str, help="JSON array of materials")
    p_sl.add_argument("--palette", type=str, help="JSON array of hex colors")
    p_sl.add_argument("--look-of-the-week", action="store_true", help="Mark as Look of the Week")

    # seed-defaults
    p_sd = subparsers.add_parser("seed-defaults", help="Seed default weekly themes and looks")
    p_sd.add_argument("--year", type=int, default=2026, help="ISO Year (default: 2026)")
    p_sd.add_argument("--current-week", action="store_true", help="Also generate looks for current week")

    args = parser.parse_args()
    Base.metadata.create_all(bind=engine)

    commands = {
        "list-themes": cmd_list_themes,
        "set-theme": cmd_set_theme,
        "list-looks": cmd_list_looks,
        "schedule-look": cmd_schedule_look,
        "seed-defaults": cmd_seed_defaults,
    }

    commands[args.command](args)


if __name__ == "__main__":
    main()
