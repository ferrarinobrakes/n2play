# -*- coding: utf-8 -*-

import logging

import app
import event
import wndMgr

import localeInfo
import ui
import uiScriptLocale
from ui_event import Event

if app.NEW_SELECT_CHARACTER:
    import snd
    import musicInfo
    from pygame.app import appInst
    import uiToolTip

LOCALE_PATH = "uiscript/" + uiScriptLocale.CODEPAGE + "_"


class SelectEmpireWindow(ui.ScriptWindow):
    if app.NEW_SELECT_CHARACTER:
        EMPIRE_NAME = {
            EMPIRE_A: localeInfo.EMPIRE_A,
            EMPIRE_B: localeInfo.EMPIRE_B,
            EMPIRE_C: localeInfo.EMPIRE_C
        }
        EMPIRE_NAME_COLOR = {
            EMPIRE_A: (0.7450, 0, 0),
            EMPIRE_B: (0.8666, 0.6156, 0.1843),
            EMPIRE_C: (0.2235, 0.2549, 0.7490)
        }

    EMPIRE_DESCRIPTION_TEXT_FILE_NAME = {
        EMPIRE_A: uiScriptLocale.EMPIREDESC_A,
        EMPIRE_B: uiScriptLocale.EMPIREDESC_B,
        EMPIRE_C: uiScriptLocale.EMPIREDESC_C,
    }

    class DescriptionBox(ui.Window):
        def __init__(self):
            ui.Window.__init__(self)
            self.SetWindowName(self.__class__.__name__)
            self.descIndex = 0

        def SetIndex(self, index):
            self.descIndex = index

        def OnRender(self):
            event.RenderEventSet(self.descIndex)

    def __init__(self, stream):
        ui.ScriptWindow.__init__(self)
        self.SetWindowName(self.__class__.__name__)
        appInst.instance().GetNet().SetPhaseWindow(PHASE_WINDOW_EMPIRE, self)
        self.SetWindowName("SelectEmpireWindow")

        self.stream = stream
        self.empireID = app.GetRandom(1, 3)
        self.descriptionBoxes = []
        self.textBoards = []



    def Close(self):

        self.ClearDictionary()
        self.descriptionBoxes = []

        if app.NEW_SELECT_CHARACTER:
            if musicInfo.selectMusic != "":
                snd.FadeOutMusic("BGM/" + musicInfo.selectMusic)

            self.toolTip = None
            self.ShowToolTip = None

        self.KillFocus()
        self.Hide()

        app.HideCursor()
        event.Destroy()
        appInst.instance().GetNet().SetPhaseWindow(PHASE_WINDOW_EMPIRE, 0)

    def Open(self):
        self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())

        self.descIndices = {
            EMPIRE_A: event.RegisterEventSet(self.EMPIRE_DESCRIPTION_TEXT_FILE_NAME[EMPIRE_A]),
            EMPIRE_B: event.RegisterEventSet(self.EMPIRE_DESCRIPTION_TEXT_FILE_NAME[EMPIRE_B]),
            EMPIRE_C: event.RegisterEventSet(self.EMPIRE_DESCRIPTION_TEXT_FILE_NAME[EMPIRE_C]),
        }

        self.__LoadScript("UIScript/SelectEmpireWindow.py")

        self.OnSelectEmpire(self.empireID)
        self.__CreateButtons()
        self.__CreateDescriptionBoxes()

        for key, val in self.descIndices.iteritems():
            event.SetFontColor(val, 127.0 / 255.0, 149.0 / 255.0, 184.0 / 255.0)
            event.SetRestrictedCount(val, 65)
            event.SetVisibleLineCount(val, 6)

        app.ShowCursor()

        if app.NEW_SELECT_CHARACTER:
            if musicInfo.selectMusic != "":
                snd.SetMusicVolume(appInst.instance().GetSettings().GetMusicVolume())
                snd.FadeInMusic("BGM/" + musicInfo.selectMusic)

                self.toolTip = uiToolTip.ToolTip()
                self.toolTip.ClearToolTip()

                self.ShowToolTip = False


        self.Show()

    def __CreateButtons(self):
        pass

    def __CreateDescriptionBoxes(self):
        self.descriptionBoxes = {
            EMPIRE_A: self.DescriptionBox(),
            EMPIRE_B: self.DescriptionBox(),
            EMPIRE_C: self.DescriptionBox()
        }

        for key, box in self.descriptionBoxes.iteritems():
            box.SetIndex(self.descIndices[key])
            box.SetParent(self.textBoards[key - 1])
            box.Show()

    def OnSelectEmpire(self, arg):
        self.empireID = arg
        snd.PlaySound("sound/ui/click.wav")

    def PrevDescriptionPage(self, idx):
        if event.IsWait(self.descIndices[idx]):
            if event.GetVisibleStartLine(self.descIndices[idx]) - 6 >= 0:
                event.SetVisibleStartLine(self.descIndices[idx], event.GetVisibleStartLine(self.descIndices[idx]) - 6)
                event.Skip(self.descIndices[idx])
        else:
            event.Skip(self.descIndices[idx])

    def NextDescriptionPage(self, idx):
        if event.IsWait(self.descIndices[idx]):
            event.SetVisibleStartLine(self.descIndices[idx], event.GetVisibleStartLine(self.descIndices[idx]) + 6)
            event.Skip(self.descIndices[idx])
        else:
            event.Skip(self.descIndices[idx])

    def __LoadScript(self, fileName):
        try:
            pyScrLoader = ui.PythonScriptLoader()
            pyScrLoader.LoadScriptFile(self, fileName)
        except:
            logging.exception("Failed to LoadScriptFile {}".format(fileName))

        try:
            GetObject = self.GetChild

            self.backGround = GetObject("BackGround")
            self.empireJinnoPanel = GetObject("jinno_panel")
            self.empireChunjoPanel = GetObject("chunjo_panel")
            self.empireShinsooPanel = GetObject("shinsoo_panel")
            self.selectButtonJinno = GetObject("select_btn_03")
            self.selectButtonChunjo = GetObject("select_btn_02")
            self.selectButtonShinsoo = GetObject("select_btn_01")

            self.textBoards.append(GetObject("text_board_shinsoo"))
            self.textBoards.append(GetObject("text_board_chunjo"))
            self.textBoards.append(GetObject("text_board_jinno"))

            self.prevArrowShinsoo = GetObject("shinsoo_left_arrow")
            self.prevArrowChunjo = GetObject("chunjo_left_arrow")
            self.prevArrowJinno = GetObject("jinno_left_arrow")

            self.nextArrowShinsoo = GetObject("shinsoo_right_arrow")
            self.nextArrowChunjo = GetObject("chunjo_right_arrow")
            self.nextArrowJinno = GetObject("jinno_right_arrow")
        except:
            logging.exception("Failed to bind script objects")

        self.selectButtonJinno.SetEvent(self.ClickSelectButtonJinno)
        self.selectButtonChunjo.SetEvent(self.ClickSelectButtonChunjo)
        self.selectButtonShinsoo.SetEvent(self.ClickSelectButtonShinsoo)

        self.prevArrowShinsoo.SetEvent(Event(self.PrevDescriptionPage, EMPIRE_A))
        self.prevArrowChunjo.SetEvent(Event(self.PrevDescriptionPage, EMPIRE_B))
        self.prevArrowJinno.SetEvent(Event(self.PrevDescriptionPage, EMPIRE_C))

        self.nextArrowShinsoo.SetEvent(Event(self.NextDescriptionPage, EMPIRE_A))
        self.nextArrowChunjo.SetEvent(Event(self.NextDescriptionPage, EMPIRE_B))
        self.nextArrowJinno.SetEvent(Event(self.NextDescriptionPage, EMPIRE_C))

        return 1

    def ClickSelectButtonShinsoo(self):
        self.OnSelectEmpire(1)
        self.ClickSelectButton()

    def ClickSelectButtonChunjo(self):
        self.OnSelectEmpire(2)
        self.ClickSelectButton()

    def ClickSelectButtonJinno(self):
        self.OnSelectEmpire(3)
        self.ClickSelectButton()


    def ClickSelectButton(self):
        self.stream.SetSelectedEmpire(self.empireID)
        self.stream.SetSelectCharacterPhase()
        self.Hide()

    def ClickExitButton(self):
        self.stream.SetLoginPhase()
        self.Hide()

    def OnUpdate(self):
        for key, idx in self.descIndices.iteritems():
            (xposEventSet, yposEventSet) = self.textBoards[key - 1].GetGlobalPosition()
            event.UpdateEventSet(idx, xposEventSet + 7, -(yposEventSet + 7))
            event.SetFontColor(idx, 203.0 / 255.0, 183.0 / 255.0, 121.0 / 255.0)

            self.descriptionBoxes[key].SetIndex(idx)


    def OnKeyDown(self, key):
        if key == app.VK_ESCAPE:
            self.ClickExitButton()
            return True




class ReselectEmpireWindow(SelectEmpireWindow):
    def ClickSelectButton(self):
        self.stream.SetSelectedEmpire(self.empireID)

        # If we selected an existing character, then we need to change its empire.
        if 0 != appInst.instance().GetNet().GetPlayer(self.stream.GetCharacterSlot()).id:
            appInst.instance().GetNet().SendChangeEmpirePacket(self.stream.GetCharacterSlot(),
                                                        self.empireID)
            self.stream.SetSelectCharacterPhase()
        else:
            self.stream.SetCreateCharacterPhase()

    def ClickExitButton(self):
        self.stream.SetSelectCharacterPhase()


#
# class ReselectEmpireWindow(SelectEmpireWindow):
#     def ClickSelectButton(self):
#         appInst.instance().GetNet().KNSW4ZCTMVWGKY3UIVWXA2LSMVIGCY3LMV2A(self.empireID)
#         self.stream.SetCreateCharacterPhase()
#         if app.NEW_SELECT_CHARACTER:
#             self.Hide()
#
#     def ClickExitButton(self):
#         if app.NEW_SELECT_CHARACTER:
#             self.stream.SetLoginPhase()
#             self.Hide()
#         else:
#             self.stream.SetSelectCharacterPhase()
