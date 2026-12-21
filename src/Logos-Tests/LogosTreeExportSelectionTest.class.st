"
Tests for the export check boxes of parts and chapters: flags default to true, toggling works, the exporter only includes the marked parts and chapters, and the flags survive a save/load round trip.
"
Class {
	#name : 'LogosTreeExportSelectionTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testAddNewPartAndChapter [
	| book originalCount newPart newChapter |
	book := LogosBook newWutan.
	originalCount := book parts size.
	newPart := book addNewPart.
	self assert: (book parts size) equals: originalCount + 1.
	self assert: (newPart chapters isEmpty).
	newChapter := book addNewChapterToPart: newPart.
	self assert: (newChapter isKindOf: LogosChapter).
	self assert: (newPart chapters size) equals: 1.
]

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testExporterRespectsIncludeFlags [
	| book directory text part |
	book := LogosBook newWutan.
	part := book addNewPart.
	book addNewChapterToPart: part.
	book parts first toggleIncludeForExport.
	directory := ((FileLocator temp / 'logos-selection-tests') / (UUID new asString)) ensureCreateDirectory.
	[ LogosExporter export: book format: #md directory: directory book: true characters: false episodes: false.
		text := ((directory children first) / '01-book.md') readStreamDo: [ :eachStream | eachStream upToEnd ].
		self assert: ((text findString: (part title) startingAt: 1) > 0).
		self assert: ((text findString: (book parts first title) startingAt: 1) = 0) ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testFlagsDefaultTrueAndToggle [
	| book part chapter |
	book := LogosBook newWutan.
	part := book parts first.
	chapter := part chapters first.
	self assert: part includeForExport.
	self assert: chapter includeForExport.
	part toggleIncludeForExport.
	self deny: part includeForExport.
	chapter toggleIncludeForExport.
	self deny: chapter includeForExport.
]

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testIncludedPartsAndChapters [
	| book partA partB |
	book := LogosBook newWutan.
	partA := book parts first.
	partB := book addNewPart.
	book addNewChapterToPart: partB.
	self assert: (book parts size = 2) description: book parts size printString.
	self assert: (book includedParts size = 2) description: book includedParts size printString.
	partA toggleIncludeForExport.
	self assert: (book includedParts size = 1) description: 'after toggle'.
	self deny: (book includedParts includes: partA).
	partB chapters first toggleIncludeForExport.
	self assert: (book includedChaptersOf: partB) isEmpty
]

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testStoreRoundTripRestoresFlags [
	| book loaded |
	book := LogosBook newWutan.
	book ensureRootFolder.
	book addNewPart.
	book parts first includeForExport: false.
	((book parts first) chapters first) includeForExport: false.
	book saveTo: (book rootFolder).
	loaded := LogosBook loadFrom: (book rootFolder).
	self deny: ((loaded parts first) includeForExport).
	self deny: (((loaded parts first) chapters first) includeForExport).
	self assert: ((loaded parts last) includeForExport).
	(loaded rootFolder) ensureDeleteAll
]

{ #category : 'tests' }
LogosTreeExportSelectionTest >> testTreeDisplayLabelCarriesCheckState [
	| book part |
	book := LogosBook newWutan.
	part := book parts first.
	self assert: (part treeDisplayLabel beginsWith: '[x] ').
	part toggleIncludeForExport.
	self assert: (part treeDisplayLabel beginsWith: '[  ] ').
]
