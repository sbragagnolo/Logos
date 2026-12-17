"
I test the LogosSheetView without any real UI: loading values from the selection announcements of characters and episodes, applying edits to the live model, persisting through the book folder, and the styles and participants list editing.
"
Class {
	#name : 'LogosSheetViewTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'book',
		'castView'
	],
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'running' }
LogosSheetViewTest >> setUp [

	super setUp.
	book := LogosBook newWutan.
	view := LogosSheetView basicNew.
	view initialize.
	temporaryDirectory := (FileLocator temp / 'logos-sheet-defaults' / UUID new asString) ensureCreateDirectory.
	LogosBook defaultBooksFolder: temporaryDirectory
]

{ #category : 'running' }
LogosSheetViewTest >> tearDown [
	"Clean the fixture and restore the standard default books folder."

	LogosBook defaultBooksFolder: nil.
	temporaryDirectory ifNotNil: [ temporaryDirectory ensureDeleteAll ]
]

{ #category : 'tests' }
LogosSheetViewTest >> testAddCharacterStyleAddsStyle [

	                                                                                     view eventCharacterSelected:
		                                                                                     (LogosCharacterSelected
			                                                                                      on: book characters first
			                                                                                      book: book).
	                                                                                     view characterStylesInput text: 'Baguazhang'.
	                                                                                     view addCharacterStyle.
	                                                                                     self assert:
		                                                                                     (book characters first styles includes:
			                                                                                      'Baguazhang').
	                                                                                     self deny:
		                                                                                     view characterStylesInput text notEmpty
]

{ #category : 'tests' }
LogosSheetViewTest >> testAddEpisodeParticipantAddsParticipant [

	view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
	view participantCandidate: (book characters first).
	view addEpisodeParticipant.
	self assert: (book episodes first participants includes: (book characters first))

]

{ #category : 'tests' }
LogosSheetViewTest >> testCharacterSelectionLoadsValues [

	view eventCharacterSelected: (LogosCharacterSelected on: book characters first book: book).
	self assert: view characterNameField text equals: 'Li Shuwen'.
	self assert: view characterBirthDateField text equals: '1862 (some sources 1864)'.
	self assert: view characterBirthPlaceField text equals: 'Wangnanliang Village, Cangzhou, Hebei'.
	self assert: (view characterPortraitField text beginsWith: 'http').
	self assert: view character == book characters first.
	self assert: view book == book
]

{ #category : 'tests' }
LogosSheetViewTest >> testEpisodeSelectionLoadsValues [

	view eventEpisodeSelected: (LogosEpisodeSelected on: book episodes first book: book).
	self assert: view episodeTitleField text equals: 'Founding of Wutan'.
	self assert: view episodeDateField text equals: 'June 1971'.
	self assert: view episodePlaceField text equals: 'Jilin Road, Taipei, Taiwan'.
	self assert: view episodeLatitudeField text notEmpty.
	self assert: view episodeLongitudeField text notEmpty.
	self assert: view episodeMapLink label equals: 'Open in Google Maps'
]

{ #category : 'tests' }
LogosSheetViewTest >> testLayoutIsASpecLayout [

	self assert: (view layout isKindOf: SpExecutableLayout)

]

{ #category : 'tests' }
LogosSheetViewTest >> testNotebookHasTwoPagesWithTitles [

	self
		assert: view notebookPresenter pages size equals: 2;
		assert: view notebookPresenter pages first title equals: 'Character';
		assert: view notebookPresenter pages last title equals: 'Episode'
]

{ #category : 'tests' }
LogosSheetViewTest >> testPassportImageForFormFramesAnyForm [

	| tallForm wideForm framed |
	tallForm := Form extent: 320 @ 410 depth: 32.
	tallForm fillColor: Color green.
	wideForm := Form extent: 400 @ 100 depth: 32.
	wideForm fillColor: Color red.
	framed := view passportImageForForm: tallForm.
	self assert: framed extent equals: 110 @ 140.
	framed := view passportImageForForm: wideForm.
	self assert: framed extent equals: 110 @ 140.
	self assert: (framed pixelValueAt: 109 @ 139) >= 0
]

{ #category : 'tests' }
LogosSheetViewTest >> testPortraitImageIsFramedAtPassportSize [

	view eventCharacterSelected: (LogosCharacterSelected on: book characters first book: book).
	self
		assert: view characterPortraitImage image extent equals: 110 @ 140;
		assert: view characterPortraitImage isAutoScale
]

{ #category : 'tests' }
LogosSheetViewTest >> testRemoveCharacterStyleRemovesIt [

	view eventCharacterSelected: (LogosCharacterSelected on: book characters first book: book).
	view removeCharacterStyle: 'Bajiquan'.
	self deny: (book characters first styles includes: 'Bajiquan').
	self assert: book characters first styles asArray equals: #( 'Piguazhang' )
]

{ #category : 'tests' }
LogosSheetViewTest >> testRemoveEpisodeParticipantRemovesIt [

	view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
	view removeEpisodeParticipant: (book characters second).
	self assert: (book episodes first participants) isEmpty

]

{ #category : 'tests' }
LogosSheetViewTest >> testSaveSheetReachesDiskForInMemoryBook [

	| characterSlug |
	view eventCharacterSelected: (LogosCharacterSelected on: book characters first book: book).
	view characterNameField text: 'Li Shuwen saved from the panel'.
	self assert: view saveSheet.
	book ensureRootFolder.
	characterSlug := LogosStore slugFor: book characters first name.
	self assert: book rootFolder notNil description: 'rootFolder is nil'.
	self
		assert: (book rootFolder pathString beginsWith: temporaryDirectory pathString)
		description: 'root: ' , book rootFolder pathString.
	self
		assert: (book rootFolder / 'characters' / ('01-' , characterSlug) / ('character.' , characterSlug , '.ston')) exists
		description: 'missing characters/' , ('01-' , characterSlug)
]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingCharacterPersistsInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
		view characterBirthPlaceField text: 'Cangzhou del norte'.
		self assert: view saveSheet.
		self
			assert: (((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.ston') readStreamDo: [ :eachStream | STON fromStream: eachStream ]) at: #birthPlace)
			equals: 'Cangzhou del norte' ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingCharacterPersistsScalarsInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
		view characterBirthPlaceField text: 'Cangzhou del norte'.
		self assert: view saveSheet.
		self
			assert: (((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.ston') readStreamDo: [ :eachStream | STON fromStream: eachStream ]) at: #birthPlace)
			equals: 'Cangzhou del norte' ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingCharacterWithoutBookAppliesToLiveModel [

	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: nil).
	view characterNameField text: 'Li Shuwen el lanza'.
	self assert: view saveSheet.
	self assert: (book characters first name) equals: 'Li Shuwen el lanza'

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingEpisodePersistsInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / UUID new asString) ensureCreateDirectory.
	[
		book saveTo: storeRoot.
		view eventEpisodeSelected: (LogosEpisodeSelected on: book episodes first book: book).
		view episodeImpactField text: 'First recorded conflict of the school'.
		self assert: view saveSheet.
		self
			assert: ((storeRoot / 'episodes' / '01-founding-of-wutan' / 'episode.founding-of-wutan.ston' readStreamDo: [ :eachStream |
					  STON fromStream: eachStream ]) at: #impact)
			equals: 'First recorded conflict of the school' ] ensure: [ storeRoot ensureDeleteAll ]
]

{ #category : 'tests' }
LogosSheetViewTest >> testSelectionThroughSharedCenterLoadsValues [

	| sharedAnnouncer |
	sharedAnnouncer := Announcer new.
	castView := LogosCastView basicNew.
	castView setModelBeforeInitialization: book.
	castView initialize.
	castView notificationCenter: sharedAnnouncer.
	view notificationCenter: sharedAnnouncer.
	view registerToEvents.
	book characters first activateOn: castView.
	self assert: (view characterNameField text) equals: 'Li Shuwen'.
	self assert: view book == book

]

{ #category : 'tests' }
LogosSheetViewTest >> testStartsWithNothingLoaded [

	self deny: view saveSheet

]
