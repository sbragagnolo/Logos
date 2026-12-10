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
	view initialize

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
LogosSheetViewTest >> testCharacterSelectionLoadsBiography [

	book characters first biography: '# Biografía de prueba'.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: (view characterBiographyField text) equals: '# Biografía de prueba'

]

{ #category : 'tests' }
LogosSheetViewTest >> testCharacterSelectionLoadsValues [

	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: (view characterNameField text) equals: 'Li Shuwen'.
	self assert: (view characterBirthDateField text) equals: '1862'.
	self assert: (view characterBirthPlaceField text) equals: 'Cangzhou'.
	self assert: view character == (book characters first).
	self assert: view book == book

]

{ #category : 'tests' }
LogosSheetViewTest >> testEpisodeSelectionLoadsValues [

	view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
	self assert: (view episodeTitleField text) equals: 'Fundación de Wutan'.
	self assert: (view episodeDateField text) equals: '1969'.
	self assert: (view episodePlaceField text) equals: 'Taichung, Taiwán'

]

{ #category : 'tests' }
LogosSheetViewTest >> testLayoutIsASpecLayout [

	self assert: (view layout isKindOf: SpExecutableLayout)

]

{ #category : 'tests' }
LogosSheetViewTest >> testNotebookHasTwoPagesWithTitles [

	self
		assert: (view notebookPresenter pages size) equals: 2;
		assert: (view notebookPresenter pages first title) equals: 'Personaje';
		assert: (view notebookPresenter pages last title) equals: 'Episodio'

]

{ #category : 'tests' }
LogosSheetViewTest >> testRemoveCharacterStyleRemovesIt [

	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	view removeCharacterStyle: 'Bajiquan'.
	self deny: (book characters first styles includes: 'Bajiquan').
	self assert: (book characters first styles asArray) equals: #( 'Piquaquan' )

]

{ #category : 'tests' }
LogosSheetViewTest >> testRemoveEpisodeParticipantRemovesIt [

	view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
	view removeEpisodeParticipant: (book characters second).
	self assert: (book episodes first participants) isEmpty

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingCharacterPersistsBiographyInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
		view characterBiographyField text: '# El lanza divina.
Nació en Cangzhou.'.
		self assert: view saveSheet.
		self
			assert: ((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') readStreamDo: [ :eachStream | eachStream contents ])
			equals: '# El lanza divina.
Nació en Cangzhou.' ]
		ensure: [ storeRoot ensureDeleteAll ]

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
LogosSheetViewTest >> testSavingCharacterWithoutBookAppliesToLiveModel [

	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: nil).
	view characterNameField text: 'Li Shuwen el lanza'.
	self assert: view saveSheet.
	self assert: (book characters first name) equals: 'Li Shuwen el lanza'

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingEpisodePersistsInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
		view episodeImpactField text: 'Primer conflicto registrado de la escuela'.
		self assert: view saveSheet.
		self
			assert: (((storeRoot / 'episodes' / '01-fundacion-de-wutan' / 'episode.fundacion-de-wutan.ston') readStreamDo: [ :eachStream | STON fromStream: eachStream ]) at: #impact)
			equals: 'Primer conflicto registrado de la escuela' ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
LogosSheetViewTest >> testSavingEpisodePersistsNarrationInFolder [

	| storeRoot |
	storeRoot := (FileLocator temp / 'logos-sheet-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
		view episodeNarrationField text: 'Todo comenzó en Taichung.'.
		self assert: view saveSheet.
		self
			assert: ((storeRoot / 'episodes' / '01-fundacion-de-wutan' / 'episode.fundacion-de-wutan.md') readStreamDo: [ :eachStream | eachStream contents ])
			equals: 'Todo comenzó en Taichung.' ]
		ensure: [ storeRoot ensureDeleteAll ]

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
