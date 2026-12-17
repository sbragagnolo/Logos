"
Tests for the embedded portrait library: the registry covers the book portraits, every embedded data set decodes into a Form, the save format file is preferred when present and the stale portrait files are removed on export.
"
Class {
	#name : 'LogosPortraitLibraryTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosPortraitLibraryTest >> testEmbeddedPortraitsDecodeIntoForms [

	LogosPortraitLibrary portraitsRegistry keysDo: [ :eachUrl |
			| form |
			form := LogosPortraitLibrary decodeFormFromBytes: (LogosPortraitLibrary embeddedDataForUrl: eachUrl).
			self deny: form isNil.
			self assert: (form width > 40 and: [ form height > 40 ]) ]
]

{ #category : 'tests' }
LogosPortraitLibraryTest >> testEmptyPortraitUrlRemovesStaleFiles [

	| folder |
	folder := (FileLocator temp / 'logos-portrait-library-tests' / UUID new asString) ensureCreateDirectory.
	[
		folder / 'portrait.png' binaryWriteStreamDo: [ :eachStream |
				eachStream nextPutAll: (ByteArray
						 with: 137
						 with: 80
						 with: 78
						 with: 71) ].
		self assert: (folder / 'portrait.png') exists.
		LogosPortraitLibrary writePortraitFileForUrl: '' intoFolder: folder.
		self deny: (folder / 'portrait.png') exists ] ensure: [ folder ensureDeleteAll ]
]

{ #category : 'tests' }
LogosPortraitLibraryTest >> testNoPortraitFormPlaceholder [

	| placeholder |
	placeholder := LogosSheetView noPortraitForm.
	self assert: placeholder extent equals: 100 @ 130.
	self deny: placeholder bits isEmpty
]

{ #category : 'tests' }
LogosPortraitLibraryTest >> testRegistryCoversTheBookPortraits [

	| book embeddedUrls |
	book := LogosBook newWutanFull.
	embeddedUrls := LogosPortraitLibrary portraitsRegistry keys.
	(book characters select: [ :each | each portraitUrl notEmpty ]) do: [ :each |
		self assert: (embeddedUrls includes: each portraitUrl) ].
	self assert: embeddedUrls size >= 10
]

{ #category : 'tests' }
LogosPortraitLibraryTest >> testSavedPortraitFileIsPreferred [

	| folder url found |
	url := 'https://www.wutan.tw/pic/lui.jpg'.
	folder := (FileLocator temp / 'logos-portrait-library-tests' / UUID new asString) ensureCreateDirectory.
	[
		folder / 'portrait.jpg' binaryWriteStreamDo: [ :eachStream |
			eachStream nextPutAll: (LogosPortraitLibrary embeddedDataForUrl: url) ].
		found := LogosPortraitLibrary passportFormForUrl: 'https://www.custom.example/unknown.jpg' diskFolder: folder.
		self deny: found isNil.
		self assert: (found width > 40 and: [ found height > 40 ]) ] ensure: [ folder ensureDeleteAll ]
]
