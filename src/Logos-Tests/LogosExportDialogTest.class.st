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
	view destinationFolder: (FileLocator temp / 'logos-dest-test').
	view formatList selectPath: #(2).
	view confirmExport.
	self assert: (((view exportRequest at: #directory) pathString) findString: 'logos-dest-test' startingAt: 1) > 0.
	self assert: (view exportRequest at: #format) equals: #pdf.
	self assert: (view exportRequest at: #book).
	self assert: (view exportRequest at: #characters).
	self assert: (view exportRequest at: #episodes)
]

{ #category : 'tests' }
LogosExportDialogTest >> testConfirmExportWithoutDestinationDoesNotBuildRequest [
	view confirmExport.
	self assert: (view exportRequest isNil)
]

{ #category : 'tests' }
LogosExportDialogTest >> testDestinationShowsInDialog [
	view destinationFolder: (FileLocator temp / 'logos-dest-test').
	self assert: ((view destinationLabel label) findString: 'logos-dest-test' startingAt: 1) > 0
]

{ #category : 'tests' }
LogosExportDialogTest >> testFormatDefaultsToMarkdown [
	self assert: (view formatSymbol) equals: #md.
]

{ #category : 'tests' }
LogosExportDialogTest >> testFormatSymbolFollowsSelection [
	view formatList selectPath: #(2).
	self assert: (view formatSymbol) equals: #pdf.
	view formatList selectPath: #(1).
	self assert: (view formatSymbol) equals: #md.
]

{ #category : 'tests' }
LogosExportDialogTest >> testLayoutIsASpecLayout [
	self assert: (view layout asSpLayout) notNil
]
