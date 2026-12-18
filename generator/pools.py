import json
import os
import re

TOKEN_RE = re.compile(r"\{[^{}]*\}")
SENTENCE_END = (".", "!", "?", "…")

PLACE_RULE = (
    "В части предложений используй метку {place} строго в форме «в районе населённого пункта {place}», "
    "чтобы падеж не менялся."
)
FACTION_RULE = " Иногда используй метку {faction} в форме «фракции {faction}»."


def names(prompt, target, batch=40):
    return {"kind": "pair", "prompt": prompt, "target": target, "batch": batch, "tokens": (), "max_len": 60}


def words(prompt, target, batch=30):
    return {"kind": "str", "prompt": prompt, "target": target, "batch": batch, "tokens": (), "max_len": 60}


def sentences(prompt, target, tokens, batch=20):
    return {"kind": "text", "prompt": prompt, "target": target, "batch": batch, "tokens": tokens, "max_len": 300}


PAIR_FORMAT = (
    'Верни JSON-массив из <N> объектов вида {"ru": "название по-русски", "en": "name in Latin letters"}.'
)
WORDS_FORMAT = "Верни JSON-массив из <N> строк."

SPECS = {
    "char_given": names(
        "Придумай <N> вымышленных личных имён персонажей космической саги в духе «Звёздных войн»: "
        "люди и инопланетяне, мужские и женские. Каждое имя — одно слово. " + PAIR_FORMAT,
        220,
    ),
    "char_family": names(
        "Придумай <N> вымышленных фамилий или прозвищ персонажей космической саги в духе «Звёздных войн». "
        "Каждая — одно или два слова. " + PAIR_FORMAT,
        220,
    ),
    "ship_name": names(
        "Придумай <N> вымышленных названий звездолётов космической саги, например «Ястреб Пустоты». " + PAIR_FORMAT,
        320,
    ),
    "vehicle_name": names(
        "Придумай <N> вымышленных названий наземной и воздушной техники космической саги "
        "(шагоходы, спидеры, танки, ганшипы). " + PAIR_FORMAT,
        260,
    ),
    "artifact_name": names(
        "Придумай <N> вымышленных названий древних артефактов и реликвий космической саги "
        "(мечи, голокроны, шлемы, кристаллы). " + PAIR_FORMAT,
        220,
    ),
    "ext_faction": words(
        "Придумай <N> вымышленных названий фракций, орденов, кланов и организаций космической саги "
        "по-русски. " + WORDS_FORMAT,
        20,
    ),
    "ext_kind": words(
        "Придумай <N> вымышленных названий разумных видов и рас космической саги по-русски. " + WORDS_FORMAT,
        25,
    ),
    "ext_character_class": words(
        "Придумай <N> названий профессий и ролей персонажей космической саги по-русски "
        "(например «Контрабандист»). " + WORDS_FORMAT,
        20,
    ),
    "ext_starship_class": words(
        "Придумай <N> названий классов звездолётов космической саги по-русски. " + WORDS_FORMAT,
        12,
    ),
    "ext_transport_class": words(
        "Придумай <N> названий классов наземной и воздушной техники космической саги по-русски. " + WORDS_FORMAT,
        12,
    ),
    "ext_manufacturer": words(
        "Придумай <N> вымышленных названий корпораций-производителей техники космической саги "
        "латиницей, одним-двумя словами. " + WORDS_FORMAT,
        20,
    ),
    "ext_weapon": words(
        "Придумай <N> названий видов оружия и снаряжения космической саги по-русски "
        "(например «Ионный пистолет»). " + WORDS_FORMAT,
        30,
    ),
    "ext_artifact_type": words(
        "Придумай <N> названий типов артефактов космической саги по-русски. " + WORDS_FORMAT,
        10,
    ),
    "desc_char_bio": sentences(
        "Напиши <N> разных предложений о происхождении и прошлом вымышленного персонажа космической саги. "
        "Не называй имён. " + PLACE_RULE + FACTION_RULE + " " + WORDS_FORMAT,
        60,
        ("{place}", "{faction}"),
    ),
    "desc_char_skill": sentences(
        "Напиши <N> разных предложений о навыках и характере вымышленного персонажа космической саги. "
        "Не называй имён. " + WORDS_FORMAT,
        60,
        (),
    ),
    "desc_char_place": sentences(
        "Напиши <N> разных предложений о том, чем вымышленный персонаж космической саги занят сейчас. "
        "Не называй имён. " + PLACE_RULE + " " + WORDS_FORMAT,
        60,
        ("{place}",),
    ),
    "desc_ship_role": sentences(
        "Напиши <N> разных предложений о назначении вымышленного звездолёта космической саги. "
        "Не называй названий. " + FACTION_RULE + " " + WORDS_FORMAT,
        60,
        ("{faction}",),
    ),
    "desc_ship_feature": sentences(
        "Напиши <N> разных предложений о технических особенностях вымышленного звездолёта космической саги. "
        "Не называй названий. " + WORDS_FORMAT,
        60,
        (),
    ),
    "desc_ship_place": sentences(
        "Напиши <N> разных предложений об истории и месте базирования вымышленного звездолёта космической саги. "
        "Не называй названий. " + PLACE_RULE + " " + WORDS_FORMAT,
        60,
        ("{place}",),
    ),
    "desc_vehicle_role": sentences(
        "Напиши <N> разных предложений о назначении вымышленной наземной или воздушной техники космической саги. "
        "Не называй названий. " + WORDS_FORMAT,
        60,
        (),
    ),
    "desc_vehicle_place": sentences(
        "Напиши <N> разных предложений об особенностях и месте использования вымышленной техники "
        "космической саги. Не называй названий. " + PLACE_RULE + " " + WORDS_FORMAT,
        60,
        ("{place}",),
    ),
    "desc_artifact_origin": sentences(
        "Напиши <N> разных предложений о происхождении вымышленного древнего артефакта космической саги. "
        "Не называй названий. " + WORDS_FORMAT,
        60,
        (),
    ),
    "desc_artifact_power": sentences(
        "Напиши <N> разных предложений о свойствах и силе вымышленного древнего артефакта космической саги. "
        "Не называй названий. " + WORDS_FORMAT,
        60,
        (),
    ),
    "desc_artifact_place": sentences(
        "Напиши <N> разных предложений о том, где и как был найден вымышленный артефакт космической саги. "
        "Не называй названий. " + PLACE_RULE + " " + WORDS_FORMAT,
        60,
        ("{place}",),
    ),
}


def clean(spec, raw):
    kind = spec["kind"]
    if kind == "pair":
        if not isinstance(raw, dict):
            return None
        ru, en = raw.get("ru"), raw.get("en")
        if not isinstance(ru, str) or not isinstance(en, str):
            return None
        ru, en = ru.strip(), en.strip()
        if not (2 <= len(ru) <= spec["max_len"] and 2 <= len(en) <= spec["max_len"]):
            return None
        if "\n" in ru + en or "{" in ru + en or not re.search(r"[A-Za-z]", en):
            return None
        return {"ru": ru, "en": en}
    if not isinstance(raw, str):
        return None
    text = raw.strip()
    if "\n" in text:
        return None
    if kind == "str":
        if not 2 <= len(text) <= spec["max_len"] or "{" in text:
            return None
        return text
    if not 25 <= len(text) <= spec["max_len"]:
        return None
    if any(token not in spec["tokens"] for token in TOKEN_RE.findall(text)):
        return None
    if not text.endswith(SENTENCE_END):
        text += "."
    return text


def item_key(spec, item):
    return (item["ru"] if spec["kind"] == "pair" else item).lower()


def recent_hint(spec, items):
    tail = items[-20:]
    if not tail:
        return ""
    shown = [i["ru"] if spec["kind"] == "pair" else i[:40] for i in tail]
    return "\nНе повторяй уже придуманное: " + "; ".join(shown) + "."


def build_prompt(spec, count, items):
    return (
        spec["prompt"].replace("<N>", str(count))
        + "\nОтвечай только JSON-массивом, без пояснений и без markdown."
        + recent_hint(spec, items)
    )


def load_pools(path):
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    return {}


def save_pools(path, pools):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(pools, f, ensure_ascii=False, indent=1)


def build_pools(path, get_client, log=print):
    pools = load_pools(path)
    for name, spec in SPECS.items():
        items = pools.setdefault(name, [])
        seen = {item_key(spec, i) for i in items}
        attempts = 0
        limit = (spec["target"] // spec["batch"] + 1) * 5
        while len(items) < spec["target"]:
            if attempts >= limit:
                log(f"  пул {name}: достигнут лимит запросов, набрано {len(items)}/{spec['target']}, идём дальше")
                break
            attempts += 1
            client = get_client()
            raw = client.ask_json_list(build_prompt(spec, spec["batch"], items))
            if not raw:
                continue
            for r in raw:
                item = clean(spec, r)
                if item is None:
                    continue
                key = item_key(spec, item)
                if key in seen:
                    continue
                seen.add(key)
                items.append(item)
            save_pools(path, pools)
            log(f"  пул {name}: {len(items)}/{spec['target']}")
    save_pools(path, pools)
    return pools

