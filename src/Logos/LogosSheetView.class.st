"
Hub panel of the character and the episode sheets. It composes a LogosCharacterView page and a LogosEpisodeView page in a notebook, listens to the selection and book announcements and orchestrates saving; the widgets and the edit logic live in the pages.
"
Class {
	#name : 'LogosSheetView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'notebookPresenter',
		'characterView',
		'episodeView',
		'book',
		'character',
		'episode'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosSheetView class >> mustStayOpen [
	"The reviewer decided the sheet panel must not be closable."

	^ true

]

{ #category : 'private - class helpers' }
LogosSheetView class >> noPortraitForm [
	"Answer the placeholder shown when a character has no portrait yet."

	| canvas |
	canvas := FormCanvas extent: 100 @ 130 depth: 32.
	canvas
		frameAndFillRectangle: (0 @ 0 corner: 99 @ 129)
		fillColor: (Color r: 0.83 g: 0.86 b: 0.90)
		borderWidth: 2
		borderColor: (Color r: 0.35 g: 0.42 b: 0.55).
	canvas
		frameAndFillRectangle: (24 @ 8 corner: 75 @ 86)
		fillColor: (Color r: 0.90 g: 0.92 b: 0.95)
		borderWidth: 1
		borderColor: (Color r: 0.55 g: 0.60 b: 0.70).
	canvas
		drawString: 'No photo'
		from: 1
		to: 8
		at: 16 @ 100
		font: nil
		color: (Color r: 0.30 g: 0.34 b: 0.45).
	^ canvas form
]

{ #category : 'actions' }
LogosSheetView >> addCharacterStyle [

	self characterView addCharacterStyle
]

{ #category : 'actions' }
LogosSheetView >> addEpisodeParticipant [

	self episodeView addEpisodeParticipant
]

{ #category : 'accessing' }
LogosSheetView >> book [

	^ book

]

{ #category : 'accessing' }
LogosSheetView >> character [

	^ character

]

{ #category : 'accessing' }
LogosSheetView >> characterBirthDateField [

	^ self characterView characterBirthDateField
]

{ #category : 'accessing' }
LogosSheetView >> characterBirthPlaceField [

	^ self characterView characterBirthPlaceField
]

{ #category : 'accessing' }
LogosSheetView >> characterDeathDateField [

	^ self characterView characterDeathDateField
]

{ #category : 'accessing' }
LogosSheetView >> characterDeathPlaceField [

	^ self characterView characterDeathPlaceField
]

{ #category : 'accessing' }
LogosSheetView >> characterMastersList [

	^ self characterView characterMastersList
]

{ #category : 'accessing' }
LogosSheetView >> characterNameField [

	^ self characterView characterNameField
]

{ #category : 'accessing' }
LogosSheetView >> characterPortraitField [

	^ self characterView characterPortraitField
]

{ #category : 'accessing' }
LogosSheetView >> characterPortraitImage [

	^ self characterView characterPortraitImage
]

{ #category : 'accessing' }
LogosSheetView >> characterStylesInput [

	^ self characterView characterStylesInput
]

{ #category : 'accessing' }
LogosSheetView >> characterStylesList [

	^ self characterView characterStylesList
]

{ #category : 'accessing' }
LogosSheetView >> characterView [

	^ characterView
]

{ #category : 'private' }
LogosSheetView >> detachFromDocument [
	"Unload the current character and episode, clearing both pages (used when the browser adopts another book)."

	character := nil.
	episode := nil.
	book := nil.
	self characterView reset.
	self episodeView reset
]

{ #category : 'accessing' }
LogosSheetView >> episode [

	^ episode

]

{ #category : 'accessing' }
LogosSheetView >> episodeContextField [

	^ self episodeView episodeContextField
]

{ #category : 'accessing' }
LogosSheetView >> episodeDateField [

	^ self episodeView episodeDateField
]

{ #category : 'accessing' }
LogosSheetView >> episodeImpactField [

	^ self episodeView episodeImpactField
]

{ #category : 'accessing' }
LogosSheetView >> episodeLatitudeField [

	^ self episodeView episodeLatitudeField
]

{ #category : 'accessing' }
LogosSheetView >> episodeLongitudeField [

	^ self episodeView episodeLongitudeField
]

{ #category : 'accessing' }
LogosSheetView >> episodeMapLink [

	^ self episodeView episodeMapLink
]

{ #category : 'accessing' }
LogosSheetView >> episodeParticipantsList [

	^ self episodeView episodeParticipantsList
]

{ #category : 'accessing' }
LogosSheetView >> episodePlaceField [

	^ self episodeView episodePlaceField
]

{ #category : 'accessing' }
LogosSheetView >> episodeTitleField [

	^ self episodeView episodeTitleField
]

{ #category : 'accessing' }
LogosSheetView >> episodeView [

	^ episodeView
]

{ #category : 'private' }
LogosSheetView >> eventCharacterSelected: anAnnouncement [
	"Remember the loaded character and book, refresh the character page plus the picker and show the character page."

	book := anAnnouncement book.
	character := anAnnouncement character.
	episode := nil.
	self characterView loadCharacter: character book: book.
	self episodeView book: book.
	self episodeView refreshParticipantPicker.
	notebookPresenter selectPageIndex: 1
]

{ #category : 'private' }
LogosSheetView >> eventEpisodeSelected: anAnnouncement [
	"Remember the loaded episode and book, refresh the episode page and show it."

	book := anAnnouncement book.
	episode := anAnnouncement episode.
	character := nil.
	self episodeView loadEpisode: episode book: book.
	notebookPresenter selectPageIndex: 2
]

{ #category : 'private - notifications' }
LogosSheetView >> informSafely: aMessage [
	"Send aString to the notification center when one is present; deprecated Object level implementation is ignored so tests and bare views stay quiet."

	self notificationCenter ifNotNil: [ :eachCenter |
			[ eachCenter inform: aMessage ]
				on: Deprecation
				do: [ nil ] ]
]

{ #category : 'initialization' }
LogosSheetView >> initializePanelWidget: aPanelWidgetPresenter [

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: self saveSheet ]

]

{ #category : 'initialization' }
LogosSheetView >> initializePresenters [
	"Compose the notebook with the character and the episode pages."

	super initializePresenters.
	characterView := self instantiate: LogosCharacterView.
	episodeView := self instantiate: LogosEpisodeView.
	notebookPresenter := self instantiate: SpNotebookPresenter.
	notebookPresenter
		addPage: (SpNotebookPage title: 'Character' provider: [ self characterView ]);
		addPage: (SpNotebookPage title: 'Episode' provider: [ self episodeView ]).
	self layout: (SpBoxLayout newTopToBottom
			 add: notebookPresenter expand: true;
			 yourself)
]

{ #category : 'accessing' }
LogosSheetView >> notebookPresenter [

	^ notebookPresenter

]

{ #category : 'private - notifications' }
LogosSheetView >> notifyEpisodeNeedsDate [
	"Warn the user that an episode was saved with no date."

	self informSafely: 'An episode needs a date, at least approximate (Gregorian year).'
]

{ #category : 'private - notifications' }
LogosSheetView >> notifyEpisodeNeedsPlace [
	"Warn the user that an episode was saved with no place."

	self informSafely: 'An episode needs a place (with coordinates if possible).'
]

{ #category : 'private - notifications' }
LogosSheetView >> notifySavedUnderFolder [
	"Tell the user where the book is kept on disk; contexts without a real notification center silently skip the notice."

	self informSafely: 'Saved under ' , book rootFolder pathString
]

{ #category : 'private' }
LogosSheetView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self pinned: self class mustStayOpen

]

{ #category : 'accessing' }
LogosSheetView >> participantCandidate [

	^ self episodeView participantCandidate
]

{ #category : 'accessing' }
LogosSheetView >> participantCandidate: aLogosCharacter [

	self episodeView participantCandidate: aLogosCharacter
]

{ #category : 'accessing' }
LogosSheetView >> participantPickList [

	^ self episodeView participantPickList
]

{ #category : 'private' }
LogosSheetView >> passportImageForForm: aForm [

	^ self characterView passportImageForForm: aForm
]

{ #category : 'private' }
LogosSheetView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Ficha' ]

]

{ #category : 'events' }
LogosSheetView >> registerToEvents [

	super registerToEvents.
	self announcer when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self announcer when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self.
	self notificationCenter when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self notificationCenter when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self

]

{ #category : 'actions' }
LogosSheetView >> removeCharacterStyle: aString [

	self characterView removeCharacterStyle: aString
]

{ #category : 'actions' }
LogosSheetView >> removeEpisodeParticipant: aLogosCharacter [

	self episodeView removeEpisodeParticipant: aLogosCharacter
]

{ #category : 'actions' }
LogosSheetView >> removeSelectedCharacterStyle [

	self characterView removeSelectedCharacterStyle
]

{ #category : 'actions' }
LogosSheetView >> removeSelectedEpisodeParticipant [

	self episodeView removeSelectedEpisodeParticipant
]

{ #category : 'actions' }
LogosSheetView >> saveSheet [
	"Apply the edited fields to the loaded entity and persist it through its book; an episode always needs a date and a place."

	character ifNotNil: [
			self characterView applyFieldsTo: character.
			book notNil ifTrue: [
					book ensureRootFolder.
					character saveOn: book.
					self notifySavedUnderFolder ].
			self characterView refreshCharacterPortrait.
			^ true ].

	episode ifNotNil: [
			self episodeView isDateMissing ifTrue: [
					self notifyEpisodeNeedsDate.
					^ false ].
			self episodeView isPlaceMissing ifTrue: [
					self notifyEpisodeNeedsPlace.
					^ false ].
			self episodeView applyFieldsTo: episode.
			book notNil ifTrue: [
					book ensureRootFolder.
					episode saveOn: book.
					self notifySavedUnderFolder ].
			self episodeView refreshEpisodeMapLink.
			^ true ].

	^ false
]
