"
Sheet page that loads and edits a LogosEpisode: scalar fields, participants, the participant picker and the Google Maps link. A page embedded by LogosSheetView; it keeps its own loaded episode and book context.
"
Class {
	#name : 'LogosEpisodeView',
	#superclass : 'SpPresenter',
	#instVars : [
		'book',
		'episode',
		'selectedParticipant',
		'participantCandidate',
		'episodeTitleField',
		'episodeDateField',
		'episodePlaceField',
		'episodeContextField',
		'episodeImpactField',
		'episodeParticipantsList',
		'participantPickList',
		'episodeLatitudeField',
		'episodeLongitudeField',
		'episodeMapLink'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'actions' }
LogosEpisodeView >> addEpisodeParticipant [
	"Add the character picked in the picker to the loaded episode."

	participantCandidate ifNil: [ ^ self ].
	episode ifNil: [ ^ self ].
	episode addParticipant: participantCandidate.
	self refreshEpisodeParticipants
]

{ #category : 'private' }
LogosEpisodeView >> applyFieldsTo: aLogosEpisode [
	"Write every field text into aLogosEpisode scalars."

	aLogosEpisode title: episodeTitleField text.
	aLogosEpisode date: episodeDateField text.
	aLogosEpisode place: episodePlaceField text.
	aLogosEpisode latitude: episodeLatitudeField text.
	aLogosEpisode longitude: episodeLongitudeField text.
	aLogosEpisode context: episodeContextField text.
	aLogosEpisode impact: episodeImpactField text
]

{ #category : 'accessing' }
LogosEpisodeView >> book [

	^ book
]

{ #category : 'accessing' }
LogosEpisodeView >> book: aLogosBook [

	book := aLogosBook
]

{ #category : 'accessing' }
LogosEpisodeView >> episode [

	^ episode
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeContextField [

	^ episodeContextField
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeDateField [

	^ episodeDateField
]

{ #category : 'initialization' }
LogosEpisodeView >> episodeFieldsGrid [
	"Grid with the scalar episode fields."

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
LogosEpisodeView >> episodeImpactField [

	^ episodeImpactField
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeLatitudeField [

	^ episodeLatitudeField
]

{ #category : 'initialization' }
LogosEpisodeView >> episodeLayout [
	"Layout of the episode page: fields, map row, participant picker and participants list."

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
LogosEpisodeView >> episodeLongitudeField [

	^ episodeLongitudeField
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeMapLink [

	^ episodeMapLink
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeParticipantsList [

	^ episodeParticipantsList
]

{ #category : 'accessing' }
LogosEpisodeView >> episodePlaceField [

	^ episodePlaceField
]

{ #category : 'accessing' }
LogosEpisodeView >> episodeTitleField [

	^ episodeTitleField
]

{ #category : 'initialization' }
LogosEpisodeView >> initializePresenters [
	"Instantiate the episode fields, the map link, the participants lists and react to coordinate or place edits."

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
	episodePlaceField whenTextChangedDo: [ self refreshEpisodeMapLink ].

	episodeParticipantsList := self newEasyTreeListView
		                           addStyle: 'stTree';
		                           roots: #(  );
		                           children: [ :eachItem | #(  ) ];
		                           display: [ :eachItem | eachItem displayName ];
		                           whenSelectedItemChangedDo: [ :eachParticipant | selectedParticipant := eachParticipant ];
		                           yourself.
	participantPickList := self newEasyTreeListView
		                       addStyle: 'stTree';
		                       roots: #(  );
		                       children: [ :eachItem | #(  ) ];
		                       display: [ :eachItem | eachItem displayName ];
		                       whenSelectedItemChangedDo: [ :eachCandidate | participantCandidate := eachCandidate ];
		                       yourself.
	self layout: self episodeLayout
]

{ #category : 'private' }
LogosEpisodeView >> isDateMissing [
	"Answer whether the loaded episode has no date typed in the field."

	^ episodeDateField text trimBoth isEmpty
]

{ #category : 'private' }
LogosEpisodeView >> isPlaceMissing [
	"Answer whether the loaded episode has no place typed in the field."

	^ episodePlaceField text trimBoth isEmpty
]

{ #category : 'updating' }
LogosEpisodeView >> loadEpisode: aLogosEpisode book: aLogosBook [
	"Load aLogosEpisode and its book, fill the fields and refresh the map link, the participants and the picker."

	episode := aLogosEpisode.
	book := aLogosBook.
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
	self refreshParticipantPicker
]

{ #category : 'private - widgets' }
LogosEpisodeView >> newButtonLabeled: aString action: aBlock [

	^ (self instantiate: SpButtonPresenter)
		  label: aString;
		  action: aBlock;
		  yourself
]

{ #category : 'private - widgets' }
LogosEpisodeView >> newLabelWithText: aString [

	^ (self instantiate: SpLabelPresenter) label: aString
]

{ #category : 'accessing' }
LogosEpisodeView >> participantCandidate [

	^ participantCandidate
]

{ #category : 'accessing' }
LogosEpisodeView >> participantCandidate: aLogosCharacter [

	participantCandidate := aLogosCharacter
]

{ #category : 'accessing' }
LogosEpisodeView >> participantPickList [

	^ participantPickList
]

{ #category : 'updating' }
LogosEpisodeView >> refreshEpisodeMapLink [
	"Point the Google Maps link at the coordinates or place currently being edited."

	| latitudeText longitudeText queryUrl |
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
LogosEpisodeView >> refreshEpisodeParticipants [
	"Reload the participants list with the loaded episode participants."

	episodeParticipantsList roots: (episode ifNil: [ #(  ) ] ifNotNil: [ episode participants asArray ])
]

{ #category : 'updating' }
LogosEpisodeView >> refreshParticipantPicker [
	"Reload the picker with the characters of the book."

	participantPickList roots: (book ifNil: [ #(  ) ] ifNotNil: [ book characters asArray ])
]

{ #category : 'actions' }
LogosEpisodeView >> removeEpisodeParticipant: aLogosCharacter [
	"Remove aLogosCharacter from the loaded episode and refresh the list."

	episode ifNil: [ ^ self ].
	episode participants remove: aLogosCharacter ifAbsent: [ nil ].
	self refreshEpisodeParticipants
]

{ #category : 'actions' }
LogosEpisodeView >> removeSelectedEpisodeParticipant [
	"Remove the participant selected in the participants list."

	selectedParticipant ifNil: [ ^ self ].
	self removeEpisodeParticipant: selectedParticipant.
	selectedParticipant := nil
]

{ #category : 'updating' }
LogosEpisodeView >> reset [
	"Clear the loaded episode and every field of the page."

	episode := nil.
	book := nil.
	episodeTitleField text: ''.
	episodeDateField text: ''.
	episodePlaceField text: ''.
	episodeLatitudeField text: ''.
	episodeLongitudeField text: ''.
	episodeContextField text: ''.
	episodeImpactField text: ''.
	self refreshEpisodeParticipants.
	self refreshParticipantPicker
]

{ #category : 'accessing' }
LogosEpisodeView >> selectedParticipant [

	^ selectedParticipant
]
