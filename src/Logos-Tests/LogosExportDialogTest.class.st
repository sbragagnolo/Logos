"
Tests for the export dialog: executable layout, the request dictionary built by confirmExport, the no folder guard and the format symbol.
"
Class {
	#name : 'LogosExportDialogTest',
	#superclass : 'TestCase',
	#instVars : [
		'view'
	],
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosExportDialogTest >> setUp [
	super setUp.
	view := LogosExportDialog basicNew.
	view initialize.
]

{ #category : 'tests' }
LogosExportDialogTest >> testConfirmExportBuildsTheRequest [
	view folderField text: '/tmp/some-export'.
	view confirmExport.
	self assert: ((view exportRequest at: #directory) pathString) equals: '/tmp/some-export'.
	self assert: (view exportRequest at: #format) equals: #md.
	self assert: (view exportRequest at: #book).
	self assert: (view exportRequest at: #characters).
	self assert: (view exportRequest at: #episodes)
]

{ #category : 'tests' }
LogosExportDialogTest >> testConfirmExportWithoutFolderDoesNotBuildRequest [
	view folderField text: ' '.
	view confirmExport.
	self assert: (view exportRequest isNil)
]

{ #category : 'tests' }
LogosExportDialogTest >> testFormatSymbolFollowsSelection [
	view formatList selectIndex: 2.
	self assert: (view formatSymbol) equals: #pdf.
]

{ #category : 'tests' }
LogosExportDialogTest >> testLayoutIsASpecLayout [
	self assert: (view layout asSpLayout) notNil
]
