Attribute VB_Name = "Declarations"
' ---------------------------------------------
' Nokia Mobile Phones
' Nokia PC Connectivity SDK
'
' Filename:         Workfile: Declarations.bas
'
' Version:          Revision: 1
'                   Date: 16.09.1999
'
' Revision History: Initial revision.
'
' Copyright (c) 1999 Nokia Mobile Phones Ltd.
'
' ---------------------------------------------

Declare Function GetPrivateProfileString Lib "kernel32" Alias "GetPrivateProfileStringA" (ByVal lpApplicationName _
    As String, ByVal lpKeyName As Any, ByVal lpDefault As String, ByVal lpReturnedString As String, _
    ByVal nSize As Long, ByVal lpFileName As String) As Long
    
Declare Function WritePrivateProfileString Lib "kernel32" Alias "WritePrivateProfileStringA" (ByVal lpApplicationName _
    As String, ByVal lpKeyName As Any, ByVal lpString As Any, ByVal lpFileName As String) As Long


