# -*- coding: utf-8 -*-


import app
import chr
import chrmgr
import player
from pack import OpenVfsFile

import localeInfo
import uiMyShopDecoration

MALE = 1
FEMALE = 0

JOB_WARRIOR = 0
JOB_ASSASSIN = 1
JOB_SURA = 2
JOB_SHAMAN = 3
JOB_WOLFMAN = 4

JOB_NAME = {
    JOB_WARRIOR: localeInfo.JOB_WARRIOR,
    JOB_ASSASSIN: localeInfo.JOB_ASSASSIN,
    JOB_SURA: localeInfo.JOB_SURA,
    JOB_SHAMAN: localeInfo.JOB_SHAMAN,
    JOB_WOLFMAN: localeInfo.JOB_WOLFMAN,
}

RACE_WARRIOR_M = 0
RACE_ASSASSIN_W = 1
RACE_SURA_M = 2
RACE_SHAMAN_W = 3
RACE_WARRIOR_W = 4
RACE_ASSASSIN_M = 5
RACE_SURA_W = 6
RACE_SHAMAN_M = 7
RACE_WOLFMAN_M = 8
RACE_WOLFMAN_W = 9

COMBO_TYPE_1 = 0
COMBO_TYPE_2 = 1
COMBO_TYPE_3 = 2

COMBO_INDEX_1 = 0
COMBO_INDEX_2 = 1
COMBO_INDEX_3 = 2
COMBO_INDEX_4 = 3
COMBO_INDEX_5 = 4
COMBO_INDEX_6 = 5


def GetOtherRaceByOwnSex(job):
    race = player.GetRace()
    sex = chr.RaceToSex(race)

    if sex == MALE:
        if job == JOB_WARRIOR:
            return RACE_WARRIOR_M
        elif job == JOB_ASSASSIN:
            return RACE_ASSASSIN_M
        elif job == JOB_SHAMAN:
            return RACE_SHAMAN_M
        elif job == JOB_SURA:
            return RACE_SURA_M
    else:
        if job == JOB_WARRIOR:
            return RACE_WARRIOR_W
        elif job == JOB_ASSASSIN:
            return RACE_ASSASSIN_W
        elif job == JOB_SHAMAN:
            return RACE_SHAMAN_W
        elif job == JOB_SURA:
            return RACE_SURA_W


HORSE_SKILL_WILDATTACK = chr.MOTION_SKILL + 121
HORSE_SKILL_CHARGE = chr.MOTION_SKILL + 122
HORSE_SKILL_SPLASH = chr.MOTION_SKILL + 123

GUILD_SKILL_DRAGONBLOOD = chr.MOTION_SKILL + 107
GUILD_SKILL_DRAGONBLESS = chr.MOTION_SKILL + 108
GUILD_SKILL_BLESSARMOR = chr.MOTION_SKILL + 109
GUILD_SKILL_SPPEDUP = chr.MOTION_SKILL + 110
GUILD_SKILL_DRAGONWRATH = chr.MOTION_SKILL + 111
GUILD_SKILL_MAGICUP = chr.MOTION_SKILL + 112

PASSIVE_GUILD_SKILL_INDEX_LIST = (151,)
ACTIVE_GUILD_SKILL_INDEX_LIST = (152, 153, 154, 155, 156, 157,)

SKILL_INDEX_DICT = []


def DefineSkillIndexDict():
    global SKILL_INDEX_DICT
    SKILL_INDEX_DICT = {
        JOB_WARRIOR: {
            1: (1, 2, 3, 4, 5, 0, 0, 0, 137, 0, 138, 0, 139, 0,),
            2: (16, 17, 18, 19, 20, 0, 0, 0, 137, 0, 138, 0, 139, 0,),
            99: (122, 123, 121, 124, 125, 129, 0, 0, 130, 131, 141, 143,),
        },
        JOB_ASSASSIN: {
            1: (31, 32, 33, 34, 35, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140,),
            2: (46, 47, 48, 49, 50, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140,),
            99: (122, 123, 121, 124, 125, 129, 0, 0, 130, 131, 141, 143,),
        },
        JOB_SURA: {
            1: (61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0,),
            2: (76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0,),
            99: (122, 123, 121, 124, 125, 129, 0, 0, 130, 131, 141, 143,),
        },
        JOB_SHAMAN: {
            1: (91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0,),
            2: (106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0,),
            9: (122, 123, 121, 124, 125, 129, 0, 0, 130, 131, 141, 143,),
        },
        JOB_WOLFMAN: {
            1: (170, 171, 172, 173, 174, 175, 0, 0, 137, 0, 138, 0, 139, 0,),
            2: (170, 171, 172, 173, 174, 175, 0, 0, 137, 0, 138, 0, 139, 0,),
            99: (122, 123, 121, 124, 125, 129, 0, 0, 130, 131, 141, 142,),
        },
    }


def RegisterSkill(race, group, empire=0):
    DefineSkillIndexDict()

    job = chr.RaceToJob(race)

    ## Character Skill
    if job in SKILL_INDEX_DICT:

        if group in SKILL_INDEX_DICT[job]:

            activeSkillList = SKILL_INDEX_DICT[job][group]

            for i in xrange(len(activeSkillList)):
                skillIndex = activeSkillList[i]

                ## 7�� 8�� ��ų�� ���⼭ �����ϸ� �ȵ�
                if i != 6 and i != 7:
                    player.SetSkill(i + 1, skillIndex)

            supportSkillList = SKILL_INDEX_DICT[job]["SUPPORT"]

            for i in xrange(len(supportSkillList)):
                player.SetSkill(i + 100 + 1, supportSkillList[i])

    ## Language Skill
    if 0 != empire:
        languageSkillList = []
        for i in xrange(3):
            if (i + 1) != empire:
                languageSkillList.append(player.SKILL_INDEX_LANGUAGE1 + i)
        for i in xrange(len(languageSkillList)):
            player.SetSkill(107 + i, languageSkillList[i])

    for i in xrange(23):
        player.SetSkill(i + 180 + 300, i + 180)

    ## Guild Skill
    for i in xrange(len(PASSIVE_GUILD_SKILL_INDEX_LIST)):
        player.SetSkill(200 + i, PASSIVE_GUILD_SKILL_INDEX_LIST[i])

    for i in xrange(len(ACTIVE_GUILD_SKILL_INDEX_LIST)):
        player.SetSkill(210 + i, ACTIVE_GUILD_SKILL_INDEX_LIST[i])


FACE_IMAGE_DICT = {
    RACE_WARRIOR_M: "d:/ymir work/ui/game/windows/face_warrior.sub",
    RACE_ASSASSIN_W: "d:/ymir work/ui/game/windows/face_assassin.sub",
    RACE_SURA_M: "d:/ymir work/ui/game/windows/face_sura.sub",
    RACE_SHAMAN_W: "d:/ymir work/ui/game/windows/face_shaman.sub",
    RACE_WOLFMAN_M: "d:/ymir work/ui/game/windows/face_wolfman.sub",
}

isInitData = 0


def __LoadShopDeco():
    for line in OpenVfsFile("%s/shop_deco.txt" % app.GetLocalePath()):
        if line[0] == '#':
            continue
        if line == "\r\n":
            continue

        tokens = line.strip().split("\t")

        type = int(tokens[0])

        if type == uiMyShopDecoration.MyShopDecoration.MODE_MODEL_VIEW:
            uiMyShopDecoration.DECO_SHOP_MODEL_LIST.append((tokens[1], int(tokens[2])))
        elif type == uiMyShopDecoration.MyShopDecoration.MODE_TITLE_VIEW:
            uiMyShopDecoration.DECO_SHOP_TITLE_LIST.append((tokens[1], tokens[2], tokens[3]))


def __LoadNamePrefix():
    for line in OpenVfsFile("%s/name_prefix.txt" % app.GetLocalePath()):
        if line[0] == '#':
            continue
        if line == "\r\n":
            continue

        tokens = line.strip().split("\t")

        type = int(tokens[0])
        chrmgr.RegisterNamePrefix(type, tokens[1])


loadGameDataDict = {
    "SHOPDECO": __LoadShopDeco,
    "NAMEPREFIX": __LoadNamePrefix,
}


def LoadGameData(name):
    global loadGameDataDict

    load = loadGameDataDict.get(name, 0)
    if load:
        loadGameDataDict[name] = 0
        load()
