; Installeur Windows d'OrdoProche (NSIS). Installation par utilisateur, sans droits administrateur.
; Usage : makensis -DSOURCE=<dossier décompressé> -DVERSION=2026.11.23 -DSORTIE=ordoproche-latest.exe installeur.nsi
Unicode true
SetCompressor /SOLID lzma
!include "MUI2.nsh"

!define NOM "OrdoProche"
!define CLE_DESINST "Software\Microsoft\Windows\CurrentVersion\Uninstall\OrdoProche"

Name "${NOM}"
OutFile "${SORTIE}"
InstallDir "$LOCALAPPDATA\Programs\OrdoProche"
InstallDirRegKey HKCU "Software\OrdoProche" "Dossier"
RequestExecutionLevel user
ManifestDPIAware true
VIProductVersion "1.0.0.0"
VIAddVersionKey /LANG=1036 "ProductName" "${NOM}"
VIAddVersionKey /LANG=1036 "FileDescription" "Installation d'OrdoProche"
VIAddVersionKey /LANG=1036 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1036 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=1036 "LegalCopyright" "OrdoProche"

!define MUI_ICON "app_icon.ico"
!define MUI_UNICON "app_icon.ico"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN "$INSTDIR\OrdoProche.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Ouvrir OrdoProche"

; Avant d'installer, OrdoProche doit être fermé : remplacer ses fichiers
; pendant qu'il tourne le fait planter (maquette validée par Jean le 09/12/2026).
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE VerifierFerme
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "French"

; Tant qu'OrdoProche.exe de ce dossier tourne (Windows refuse alors de
; l'ouvrir en écriture) : fenêtre Réessayer / Annuler. Ne regarde que le
; fichier que l'installeur va remplacer, et ne ferme jamais l'application
; soi-même (une ordonnance peut être en cours). Première installation :
; le fichier n'existe pas, rien à vérifier.
Function VerifierFerme
  boucle:
    IfFileExists "$INSTDIR\OrdoProche.exe" 0 ferme
    ClearErrors
    FileOpen $0 "$INSTDIR\OrdoProche.exe" a
    IfErrors ouvert
    FileClose $0
    Goto ferme
  ouvert:
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "OrdoProche est ouvert sur cet ordinateur.$\r$\n$\r$\nFermez-le avant d'installer la mise à jour (enregistrez d'abord le document en cours), puis cliquez sur Réessayer." IDRETRY boucle
    Quit
  ferme:
FunctionEnd

Function .onInit
  Call VerifierFerme
FunctionEnd

Section "OrdoProche"
  SetOutPath "$INSTDIR"
  ; Une mise à jour remplace les fichiers du logiciel ; les données (ordonnances,
  ; patients, code d'activation) sont ailleurs et ne sont jamais touchées.
  RMDir /r "$INSTDIR\data"
  File /r "${SOURCE}\*.*"
  WriteUninstaller "$INSTDIR\Desinstaller.exe"
  CreateShortcut "$SMPROGRAMS\OrdoProche.lnk" "$INSTDIR\OrdoProche.exe"
  CreateShortcut "$DESKTOP\OrdoProche.lnk" "$INSTDIR\OrdoProche.exe"
  WriteRegStr HKCU "Software\OrdoProche" "Dossier" "$INSTDIR"
  WriteRegStr HKCU "${CLE_DESINST}" "DisplayName" "${NOM}"
  WriteRegStr HKCU "${CLE_DESINST}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${CLE_DESINST}" "DisplayIcon" "$INSTDIR\OrdoProche.exe"
  WriteRegStr HKCU "${CLE_DESINST}" "Publisher" "OrdoProche"
  WriteRegStr HKCU "${CLE_DESINST}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${CLE_DESINST}" "UninstallString" '"$INSTDIR\Desinstaller.exe"'
  WriteRegDWORD HKCU "${CLE_DESINST}" "NoModify" 1
  WriteRegDWORD HKCU "${CLE_DESINST}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  ; Ne supprime que le logiciel : les données restent sur l'ordinateur.
  Delete "$SMPROGRAMS\OrdoProche.lnk"
  Delete "$DESKTOP\OrdoProche.lnk"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "${CLE_DESINST}"
  DeleteRegKey HKCU "Software\OrdoProche"
SectionEnd
