"
I am the editable sheet panel of the Logos browser: I load the character or episode announced from the cast index, show and let the reviewer edit its values (scalar fields plus editable styles and participants lists, known masters read-only), and persist through the book store on the panel save request.
"
Class {
	#name : 'LogosSheetView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'notebookPresenter',
		'characterPage',
		'episodePage',
		'book',
		'character',
		'episode',
		'selectedStyle',
		'selectedParticipant',
		'participantCandidate',
		'characterNameField',
		'characterBirthDateField',
		'characterBirthPlaceField',
		'characterDeathDateField',
		'characterDeathPlaceField',
		'characterStylesList',
		'characterStylesInput',
		'characterMastersList',
		'episodeTitleField',
		'episodeDateField',
		'episodePlaceField',
		'episodeContextField',
		'episodeImpactField',
		'episodeParticipantsList',
		'participantPickList',
		'characterPortraitField',
		'characterPortraitImage',
		'episodeLatitudeField',
		'episodeLongitudeField',
		'episodeMapLink'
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

	character ifNil: [ ^ self ].
	characterStylesInput text notEmpty
		ifFalse: [ ^ self ].
	character addStyle: characterStylesInput text.
	characterStylesInput text: ''.
	self refreshCharacterStyles

]

{ #category : 'actions' }
LogosSheetView >> addEpisodeParticipant [

	participantCandidate ifNil: [ ^ self ].
	episode ifNil: [ ^ self ].
	episode addParticipant: participantCandidate.
	self refreshEpisodeParticipants

]

{ #category : 'private' }
LogosSheetView >> applyCharacterFields [

	character name: characterNameField text.
	character birthDate: characterBirthDateField text.
	character birthPlace: characterBirthPlaceField text.
	character deathDate: characterDeathDateField text.
	character deathPlace: characterDeathPlaceField text.
	character portraitUrl: characterPortraitField text
]

{ #category : 'private' }
LogosSheetView >> applyEpisodeFields [

	episode title: episodeTitleField text.
	episode date: episodeDateField text.
	episode place: episodePlaceField text.
	episode latitude: episodeLatitudeField text.
	episode longitude: episodeLongitudeField text.
	episode context: episodeContextField text.
	episode impact: episodeImpactField text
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

	^ characterBirthDateField

]

{ #category : 'accessing' }
LogosSheetView >> characterBirthPlaceField [

	^ characterBirthPlaceField

]

{ #category : 'accessing' }
LogosSheetView >> characterDeathDateField [

	^ characterDeathDateField

]

{ #category : 'accessing' }
LogosSheetView >> characterDeathPlaceField [

	^ characterDeathPlaceField

]

{ #category : 'initialization' }
LogosSheetView >> characterFieldsGrid [

	^ SpGridLayout new
		  columnHomogeneous: false;
		  column: 2 expand: true;
		  add: 'Name' atPoint: 1 @ 1;
		  add: characterNameField atPoint: 2 @ 1;
		  add: 'Birth date' atPoint: 1 @ 2;
		  add: characterBirthDateField atPoint: 2 @ 2;
		  add: 'Birth place' atPoint: 1 @ 3;
		  add: characterBirthPlaceField atPoint: 2 @ 3;
		  add: 'Death date' atPoint: 1 @ 4;
		  add: characterDeathDateField atPoint: 2 @ 4;
		  add: 'Death place' atPoint: 1 @ 5;
		  add: characterDeathPlaceField atPoint: 2 @ 5;
		  add: 'Portrait URL' atPoint: 1 @ 6;
		  add: characterPortraitField atPoint: 2 @ 6;
		  yourself
]

{ #category : 'accessing' }
LogosSheetView >> characterFolder [
	"Folder where the loaded character lives in the save format, when the book is rooted and the character is store; answer nil otherwise."

	(book isNil or: [ book rootFolder isNil or: [ character isNil ] ]) ifTrue: [ ^ nil ].
	^ book rootFolder / 'characters' / (LogosStore slugFor: character name)
]

{ #category : 'accessing' }
LogosSheetView >> characterMastersList [

	^ characterMastersList

]

{ #category : 'accessing' }
LogosSheetView >> characterNameField [

	^ characterNameField

]

{ #category : 'initialization' }
LogosSheetView >> characterPageLayout [

	| stylesRow passportRow |
	stylesRow := SpBoxLayout newLeftToRight
		             add: characterStylesInput;
		             add: (self newButtonLabeled: 'Add style' action: [ self addCharacterStyle ]);
		             add: (self newButtonLabeled: 'Remove style' action: [ self removeSelectedCharacterStyle ]);
		             yourself.
	passportRow := SpBoxLayout newLeftToRight
		               add: (self newLabelWithText: 'Passport photo');
		               add: characterPortraitImage withConstraints: [ :eachImage |
				               eachImage
					               width: 10;
					               height: 10 ];
		               add: (self newButtonLabeled: 'Show photo' action: [ self refreshCharacterPortrait ]);
		               yourself.
	^ SpBoxLayout newTopToBottom
		  add: passportRow;
		  add: self characterFieldsGrid;
		  add: stylesRow;
		  add: characterStylesList expand: true;
		  add: (self newLabelWithText: 'Known masters');
		  add: characterMastersList expand: true;
		  yourself
]

{ #category : 'accessing' }
LogosSheetView >> characterPortraitField [

	^ characterPortraitField
]

{ #category : 'accessing' }
LogosSheetView >> characterPortraitImage [

	^ characterPortraitImage
]

{ #category : 'accessing' }
LogosSheetView >> characterStylesInput [

	^ characterStylesInput

]

{ #category : 'accessing' }
LogosSheetView >> characterStylesList [

	^ characterStylesList

]

{ #category : 'private' }
LogosSheetView >> detachFromDocument [
	"Unload the current character/episode and clear the sheet fields (used when the browser adopts another book)."
	character := nil.
	episode := nil.
	book := nil.
	characterNameField text: ''.
	characterBirthDateField text: ''.
	characterBirthPlaceField text: ''.
	characterDeathDateField text: ''.
	characterDeathPlaceField text: ''.
	characterPortraitField text: ''.
	episodeTitleField text: ''.
	episodeDateField text: ''.
	episodePlaceField text: ''.
	episodeLatitudeField text: ''.
	episodeLongitudeField text: ''.
	episodeContextField text: ''.
	episodeImpactField text: ''.
	self refreshCharacterPortrait.
	self refreshCharacterStyles.
	self refreshCharacterMasters.
	self refreshEpisodeParticipants.
	self refreshParticipantPicker
]

{ #category : 'accessing' }
LogosSheetView >> episode [

	^ episode

]

{ #category : 'accessing' }
LogosSheetView >> episodeContextField [

	^ episodeContextField

]

{ #category : 'accessing' }
LogosSheetView >> episodeDateField [

	^ episodeDateField

]

{ #category : 'initialization' }
LogosSheetView >> episodeFieldsGrid [

	^ SpGridLayout new
		  columnHomogeneous: false;
		  column: 2 expand: true;
		  add: 'Title' atPoint: 1 @ 1;
		  add: episodeTitleField atPoint: 2 @ 1;
		  add: 'Date (at least approximate)' atPoint: 1 @ 2;
		  add: episodeDateField atPoint: 2 @ 2;
		  add: 'Place' atPoint: 1 @ 3;
		  add: episodePlaceField atPoint: 2 @ 3;
		  add: 'Latitude' atPoint: 1 @ 4;
		  add: episodeLatitudeField atPoint: 2 @ 4;
		  add: 'Longitude' atPoint: 1 @ 5;
		  add: episodeLongitudeField atPoint: 2 @ 5;
		  add: 'Context' atPoint: 1 @ 6;
		  add: episodeContextField atPoint: 2 @ 6;
		  add: 'Impact' atPoint: 1 @ 7;
		  add: episodeImpactField atPoint: 2 @ 7;
		  yourself
]

{ #category : 'accessing' }
LogosSheetView >> episodeImpactField [

	^ episodeImpactField

]

{ #category : 'accessing' }
LogosSheetView >> episodeLatitudeField [

	^ episodeLatitudeField
]

{ #category : 'accessing' }
LogosSheetView >> episodeLongitudeField [

	^ episodeLongitudeField
]

{ #category : 'accessing' }
LogosSheetView >> episodeMapLink [

	^ episodeMapLink
]

{ #category : 'initialization' }
LogosSheetView >> episodePageLayout [

	| participantsRow mapRow |
	participantsRow := SpBoxLayout newLeftToRight
		                   add: (self newButtonLabeled: 'Add participant' action: [ self addEpisodeParticipant ]);
		                   add: (self newButtonLabeled: 'Remove participant' action: [ self removeSelectedEpisodeParticipant ]);
		                   yourself.
	mapRow := SpBoxLayout newLeftToRight
		          add: (self newLabelWithText: 'Place on map');
		          add: episodeMapLink;
		          yourself.
	^ SpBoxLayout newTopToBottom
		  add: self episodeFieldsGrid;
		  add: mapRow;
		  add: (self newLabelWithText: 'Choose participant character');
		  add: participantPickList expand: true;
		  add: participantsRow;
		  add: episodeParticipantsList expand: true;
		  yourself
]

{ #category : 'accessing' }
LogosSheetView >> episodeParticipantsList [

	^ episodeParticipantsList

]

{ #category : 'accessing' }
LogosSheetView >> episodePlaceField [

	^ episodePlaceField

]

{ #category : 'accessing' }
LogosSheetView >> episodeTitleField [

	^ episodeTitleField

]

{ #category : 'private' }
LogosSheetView >> eventCharacterSelected: anAnnouncement [

	book := anAnnouncement book.
	character := anAnnouncement character.
	episode := nil.
	selectedStyle := nil.
	characterNameField text: character name.
	characterBirthDateField text: character birthDate.
	characterBirthPlaceField text: character birthPlace.
	characterDeathDateField text: character deathDate.
	characterDeathPlaceField text: character deathPlace.
	characterPortraitField text: character portraitUrl.
	self refreshCharacterPortrait.
	self refreshCharacterStyles.
	self refreshCharacterMasters.
	self refreshParticipantPicker.
	notebookPresenter selectPageIndex: 1
]

{ #category : 'private' }
LogosSheetView >> eventEpisodeSelected: anAnnouncement [

	book := anAnnouncement book.
	episode := anAnnouncement episode.
	character := nil.
	selectedParticipant := nil.
	participantCandidate := nil.
	episodeTitleField text: episode title.
	episodeDateField text: episode date.
	episodePlaceField text: episode place.
	episodeLatitudeField text: episode latitude.
	episodeLongitudeField text: episode longitude.
	episodeContextField text: episode context.
	episodeImpactField text: episode impact.
	self refreshEpisodeMapLink.
	self refreshEpisodeParticipants.
	self refreshParticipantPicker.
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

	super initializePresenters.
	self instantiateFields.
	self instantiateLists.
	characterPage := self instantiate: SpPresenter.
	characterPage layout: self characterPageLayout.
	episodePage := self instantiate: SpPresenter.
	episodePage layout: self episodePageLayout.
	notebookPresenter := self instantiate: SpNotebookPresenter.
	notebookPresenter
		addPage: (SpNotebookPage title: 'Character' provider: [ characterPage ]);
		addPage: (SpNotebookPage title: 'Episode' provider: [ episodePage ]).
	self layout: (SpBoxLayout newTopToBottom
			 add: notebookPresenter expand: true;
			 yourself)
]

{ #category : 'initialization' }
LogosSheetView >> instantiateFields [

	characterNameField := self instantiate: SpTextPresenter.
	characterBirthDateField := self instantiate: SpTextPresenter.
	characterBirthPlaceField := self instantiate: SpTextPresenter.
	characterDeathDateField := self instantiate: SpTextPresenter.
	characterDeathPlaceField := self instantiate: SpTextPresenter.
	characterPortraitField := self instantiate: SpTextPresenter.
	characterPortraitImage := self instantiate: SpImagePresenter.
	characterPortraitImage beAutoScale.
	episodeTitleField := self instantiate: SpTextPresenter.
	episodeDateField := self instantiate: SpTextPresenter.
	episodePlaceField := self instantiate: SpTextPresenter.
	episodeContextField := self instantiate: SpTextPresenter.
	episodeImpactField := self instantiate: SpTextPresenter.
	episodeLatitudeField := self instantiate: SpTextPresenter.
	episodeLongitudeField := self instantiate: SpTextPresenter.
	episodeMapLink := self instantiate: SpLinkPresenter.
	episodeMapLink label: 'Open in Google Maps'.
	episodeLatitudeField whenTextChangedDo: [ self refreshEpisodeMapLink ].
	episodeLongitudeField whenTextChangedDo: [ self refreshEpisodeMapLink ].
	episodePlaceField whenTextChangedDo: [ self refreshEpisodeMapLink ]
]

{ #category : 'initialization' }
LogosSheetView >> instantiateLists [

	                                                                                     characterStylesList := self
		                                                                                                            newEasyTreeListView
		                                                                                                            addStyle: 'stTree';
		                                                                                                            roots: #(  );
		                                                                                                            children: [
			                                                                                                            :eachItem | #(  ) ];
		                                                                                                            display: [ :eachItem |
			                                                                                                            eachItem asString ];
		                                                                                                            yourself.
	                                                                                     characterStylesInput := self instantiate:
		                                                                                                             SpTextPresenter.
	                                                                                     characterMastersList := self
		                                                                                                             newEasyTreeListView
		                                                                                                             addStyle: 'stTree';
		                                                                                                             roots: #(  );
		                                                                                                             children: [
			                                                                                                             :eachItem | #(  ) ];
		                                                                                                             display: [
			                                                                                                             :eachItem |
			                                                                                                             eachItem
				                                                                                                             displayName ];
		                                                                                                             yourself.
	                                                                                     episodeParticipantsList := self
		                                                                                                                newEasyTreeListView
		                                                                                                                addStyle:
			                                                                                                                'stTree';
		                                                                                                                roots: #(  );
		                                                                                                                children: [
			                                                                                                                :eachItem |
			                                                                                                                #(  ) ];
		                                                                                                                display: [
			                                                                                                                :eachItem |
			                                                                                                                eachItem
				                                                                                                                displayName ];
		                                                                                                                yourself.
	                                                                                     participantPickList := self
		                                                                                                            newEasyTreeListView
		                                                                                                            addStyle: 'stTree';
		                                                                                                            roots: #(  );
		                                                                                                            children: [
			                                                                                                            :eachItem | #(  ) ];
		                                                                                                            display: [ :eachItem |
			                                                                                                            eachItem
				                                                                                                            displayName ];
		
		                                                                                                            whenSelectedItemChangedDo: [
			                                                                                                            :eachCandidate |
			                                                                                                            participantCandidate := eachCandidate ];
		                                                                                                            yourself.
	                                                                                     characterStylesList
		                                                                                     whenSelectedItemChangedDo: [ :eachStyle |
		                                                                                     selectedStyle := eachStyle ].
	                                                                                     episodeParticipantsList
		                                                                                     whenSelectedItemChangedDo: [
		                                                                                     :eachParticipant |
		                                                                                     selectedParticipant := eachParticipant ]
]

{ #category : 'private' }
LogosSheetView >> newButtonLabeled: aString action: aBlock [

	^ (self instantiate: SpButtonPresenter)
		label: aString;
		action: aBlock;
		yourself

]

{ #category : 'private' }
LogosSheetView >> newLabelWithText: aString [

	^ (self instantiate: SpLabelPresenter) label: aString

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

	^ participantCandidate

]

{ #category : 'accessing' }
LogosSheetView >> participantCandidate: aLogosCharacter [
	participantCandidate := aLogosCharacter

]

{ #category : 'accessing' }
LogosSheetView >> participantPickList [

	^ participantPickList

]

{ #category : 'private' }
LogosSheetView >> passportImageForForm: aForm [
	"Scale aForm into the passport frame of 110 by 140, centered on a light background, so every portrait is seen at photo size."

	| backing scaled origin blitter |
	scaled := aForm scaledToSize: 110 @ 140.
	backing := Form extent: 110 @ 140 depth: 32.
	(FormCanvas on: backing) fillColor: (Color r: 0.93 g: 0.94 b: 0.96).
	origin := (110 - scaled width max: 0) // 2 @ (140 - scaled height max: 0) // 2.
	blitter := BitBlt
		           destForm: backing
		           sourceForm: scaled
		           halftoneForm: nil
		           combinationRule: 34
		           destOrigin: origin
		           sourceOrigin: 0 @ 0
		           extent: scaled extent
		           clipRect: backing boundingBox.
	blitter copyBits.
	^ backing
]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterMasters [

	characterMastersList roots: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character knownMasters asArray ])

]

{ #category : 'private' }
LogosSheetView >> refreshCharacterPortrait [
	"Load the portrait of the loaded character scaled to the passport frame, preferring the embedded portrait and the saved file."

	| form |
	character ifNil: [ ^ self ].
	character portraitUrl isEmpty ifTrue: [
			characterPortraitImage image: (self passportImageForForm: self class noPortraitForm).
			^ self ].
	form := LogosPortraitLibrary passportFormForUrl: character portraitUrl diskFolder: self characterFolder.
	characterPortraitImage image: (self passportImageForForm: (form ifNil: [ self class noPortraitForm ]))
]

{ #category : 'updating' }
LogosSheetView >> refreshCharacterStyles [

	characterStylesList roots: (character
		ifNil: [ #(  ) ]
		ifNotNil: [ character styles asArray ])

]

{ #category : 'private' }
LogosSheetView >> refreshEpisodeMapLink [
	"Point the Google Maps link at the coordinates or place currently being edited."

	| latitudeText longitudeText queryUrl |
	character ifNotNil: [ ^ self ].
	episode ifNil: [ ^ self ].
	latitudeText := episodeLatitudeField text trimBoth.
	longitudeText := episodeLongitudeField text trimBoth.
	(latitudeText notEmpty and: [ longitudeText notEmpty ])
		ifTrue: [ queryUrl := 'https://www.google.com/maps/search/?api=1&query=' , latitudeText , ',' , longitudeText ]
		ifFalse: [
				episodePlaceField text trimBoth isEmpty
					ifTrue: [ queryUrl := nil ]
					ifFalse: [
						queryUrl := 'https://www.google.com/maps/search/?api=1&query='
						            , (episodePlaceField text trimBoth copyReplaceAll: ' ' with: '+') ] ].
	queryUrl
		ifNil: [
				episodeMapLink action: [ ].
				episodeMapLink label: 'No place to map yet' ]
		ifNotNil: [
				episodeMapLink url: queryUrl.
				episodeMapLink label: 'Open in Google Maps' ]
]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipants [

	episodeParticipantsList roots: (episode
		ifNil: [ #(  ) ]
		ifNotNil: [ episode participants asArray ])

]

{ #category : 'updating' }
LogosSheetView >> refreshEpisodeParticipantsDropList [

	episodeParticipantsDropList items: (book
		ifNil: [ #(  ) ]
		ifNotNil: [ book characters ])

]

{ #category : 'updating' }
LogosSheetView >> refreshParticipantPicker [

	participantPickList roots: (book
		ifNil: [ #(  ) ]
		ifNotNil: [ book characters asArray ])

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

	character ifNil: [ ^ self ].
	character styles remove: aString ifAbsent: [ nil ].
	self refreshCharacterStyles

]

{ #category : 'actions' }
LogosSheetView >> removeEpisodeParticipant: aLogosCharacter [

	episode ifNil: [ ^ self ].
	episode participants remove: aLogosCharacter ifAbsent: [ nil ].
	self refreshEpisodeParticipants

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedCharacterStyle [

	selectedStyle ifNil: [ ^ self ].
	self removeCharacterStyle: selectedStyle.
	selectedStyle := nil

]

{ #category : 'actions' }
LogosSheetView >> removeSelectedEpisodeParticipant [

	selectedParticipant ifNil: [ ^ self ].
	self removeEpisodeParticipant: selectedParticipant.
	selectedParticipant := nil

]

{ #category : 'actions' }
LogosSheetView >> saveSheet [
	"Apply the edited fields to the loaded entity and persist it through its book; an episode always needs a date and a place."

	character ifNotNil: [
			self applyCharacterFields.
			book notNil ifTrue: [
					book ensureRootFolder.
					character saveOn: book.
					self notifySavedUnderFolder ].
			self refreshCharacterPortrait.
			^ true ].
	episode ifNotNil: [
			episodeDateField text trimBoth isEmpty ifTrue: [
					self notifyEpisodeNeedsDate.
					^ false ].
			episodePlaceField text trimBoth isEmpty ifTrue: [
					self notifyEpisodeNeedsPlace.
					^ false ].
			self applyEpisodeFields.
			book notNil ifTrue: [
					book ensureRootFolder.
					episode saveOn: book.
					self notifySavedUnderFolder ].
			self refreshEpisodeMapLink.
			^ true ].
	^ false
]

{ #category : 'accessing' }
LogosSheetView >> selectedParticipant [

	^ selectedParticipant

]

{ #category : 'accessing' }
LogosSheetView >> selectedParticipant: aLogosCharacter [
	selectedParticipant := aLogosCharacter

]

{ #category : 'accessing' }
LogosSheetView >> selectedStyle [

	^ selectedStyle

]

{ #category : 'accessing' }
LogosSheetView >> selectedStyle: aString [
	selectedStyle := aString

]
