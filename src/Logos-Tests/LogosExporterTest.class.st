"
Tests for the Markdown and PDF export: file sets by option, alphabetical characters and episodes ordered newest first.
"
Class {
	#name : 'LogosExporterTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosExporterTest >> testCharactersAreExportedInAlphabeticalOrder [
	| book directory text firstSecond |
	book := LogosBook newWutanFull.
	directory := ((FileLocator temp / 'logos-exporter-tests') / (UUID new asString)) ensureCreateDirectory.
	[ LogosExporter export: book format: #md directory: directory book: false characters: true episodes: false.
		text := ((directory children first) / '02-characters.md') readStreamDo: [ :eachStream | eachStream upToEnd ].
		firstSecond := Array
			with: (text findString: '## Adam Hsu' startingAt: 1)
			with: (text findString: '## They Soon Tuan' startingAt: 1).
		self assert: (firstSecond first > 0 and: [ firstSecond first < firstSecond second ]) ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosExporterTest >> testEpisodesAreExportedFromNewestToOldest [
	| book directory text pos2025 pos1998 pos1916 |
	book := LogosBook newWutanFull.
	directory := ((FileLocator temp / 'logos-exporter-tests') / (UUID new asString)) ensureCreateDirectory.
	[ LogosExporter export: book format: #md directory: directory book: false characters: false episodes: true.
		text := ((directory children first) / '03-episodes.md') readStreamDo: [ :eachStream | eachStream upToEnd ].
		pos2025 := text findString: (String cr , '## 2025') startingAt: 1.
		pos1998 := text findString: (String cr , '## 1998') startingAt: 1.
		pos1916 := text findString: (String cr , '## 1916') startingAt: 1.
		self assert: (pos2025 > 0 and: [ (pos2025 < pos1998) and: [ pos1998 < pos1916 ] ]) ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosExporterTest >> testExportOnlyBookWritesOneFile [
	| book directory files |
	book := LogosBook newWutanFull.
	directory := ((FileLocator temp / 'logos-exporter-tests') / (UUID new asString)) ensureCreateDirectory.
	[ files := LogosExporter export: book format: #md directory: directory book: true characters: false episodes: false.
		self assert: files size equals: 1.
		self assert: (files first basename) equals: '01-book.md' ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosExporterTest >> testFullExportWritesThreeMarkdownFiles [
	| book directory files |
	book := LogosBook newWutanFull.
	directory := ((FileLocator temp / 'logos-exporter-tests') / (UUID new asString)) ensureCreateDirectory.
	[ files := LogosExporter export: book format: #md directory: directory book: true characters: true episodes: true.
		self assert: files size equals: 3.
		self assert: ((files collect: [ :each | each basename ]) includesAll: #('01-book.md' '02-characters.md' '03-episodes.md')).
		files do: [ :each | self assert: each size > 2000 ] ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosExporterTest >> testPdfExportProducesValidFile [
	| book directory files bytes text |
	book := LogosBook newWutanFull.
	directory := ((FileLocator temp / 'logos-exporter-tests') / (UUID new asString)) ensureCreateDirectory.
	[ files := LogosExporter export: book format: #pdf directory: directory book: true characters: true episodes: true.
		self assert: files size equals: 3.
		bytes := files first binaryReadStreamDo: [ :eachStream | eachStream upToEnd ].
		text := String streamContents: [ :eachStream2 | bytes do: [ :eachByte | eachStream2 nextPut: (Character value: eachByte) ] ].
		self assert: (text beginsWith: '%PDF-1.4').
		self assert: (text includesSubstring: '%%EOF') ]
		ensure: [ directory ensureDeleteAll ]
]
