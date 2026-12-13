#!/usr/bin/env python3
"""استيراد الزوامل الجديدة لأداء عيسى الليث من mmy.ye إلى layth/feed.txt.

الشرط: العنوان يجب أن يحتوي «عيسى الليث» فقط (لا يُستورد أي زامل لغيره).
المصدر: آخر المنشورات من REST API + og:video:url من صفحة المنشور.
الصوت: يُفضّل .mp3 (HEAD 200) وإلا mp4 بدقة 480.
"""
import html
import json
import os
import re
import urllib.parse
import urllib.request

FEED = "layth/feed.txt"
SEEN = "layth/imported_mmy.txt"
UA = {"User-Agent": "Mozilla/5.0 (zawamil-layth-sync)"}
FILTER = "عيسى الليث"
API = ("https://mmy.ye/wp-json/wp/v2/posts?per_page=100"
       "&_fields=id,date,link,title&orderby=date&order=desc")


def fetch(url, head=False):
    enc = urllib.parse.quote(url, safe=":/?&=%#")
    req = urllib.request.Request(enc, headers=UA,
                                 method="HEAD" if head else "GET")
    return urllib.request.urlopen(req, timeout=40)


def main():
    feed = open(FEED, encoding="utf-8").read() if os.path.exists(FEED) else ""
    seen = set()
    if os.path.exists(SEEN):
        seen.update(open(SEEN, encoding="utf-8").read().split())
    feed_titles = []
    for line in feed.splitlines():
        if "|" in line and not line.startswith("#"):
            feed_titles.append(re.sub(r"\s+", " ",
                                      line.split("|")[0].strip()).lower())

    posts = json.load(fetch(API))
    added = []
    for p in posts:
        pid = str(p["id"])
        title = html.unescape(re.sub(r"<[^>]+>", "", p["title"]["rendered"]))
        title = re.sub(r"\s+", " ", title).strip()
        if FILTER not in title:
            continue                      # ليس لأداء عيسى الليث → تجاهل
        if pid in seen:
            continue
        norm = title.lower()
        if any(ft and (ft in norm or norm[:20] in ft) for ft in feed_titles):
            seen.add(pid)                 # موجود بالفعل في القائمة
            continue
        try:
            page = fetch(p["link"]).read().decode("utf-8", "ignore")
        except Exception as e:            # صفحة المنشور → جرّب لاحقاً
            print("page fail", pid, e)
            continue
        m = (re.search(r'property="og:video:url"\s+content="([^"]+)"', page)
             or re.search(r'content="([^"]+)"\s+property="og:video:url"', page))
        if not m:
            seen.add(pid)                 # بلا وسائط → ليس زاملاً صوتياً
            continue
        ogv = html.unescape(m.group(1))
        base = re.sub(r"_\d+\.mp4$", "", ogv)
        url = None
        for cand in (base + ".mp3", ogv):  # الصوت أولاً ثم فيديو 480
            try:
                if fetch(cand, head=True).status == 200:
                    url = cand
                    break
            except Exception:
                pass
        if not url:
            seen.add(pid)
            continue
        clean = re.sub(r"\s*1448هـ\s*$", "", title)
        clean = clean.replace("مونتاج زامل | ", "").strip(" |–- ")
        feed = feed.rstrip("\n") + "\n" + f"{clean} | جديد | {url}\n"
        seen.add(pid)
        added.append(clean)
        print("ADDED:", clean, "->", url.rsplit("/", 1)[-1])

    open(SEEN, "w", encoding="utf-8").write("\n".join(sorted(seen)) + "\n")
    if added:
        open(FEED, "w", encoding="utf-8").write(feed)
    print("DONE added =", len(added))


if __name__ == "__main__":
    main()
