"
Sheet page that loads and edits a LogosCharacter: scalar fields, styles, known masters and the passport portrait. A page embedded by LogosSheetView; it is a plain presenter that keeps its own loaded character and answers widget accessors to its host.
"
Class {
	#name : 'LogosCharacterView',
	#superclass : 'SpPresenter',
	#instVars : [
		'book',
		'character',
		'selectedStyle',
		'characterNameField',
		'characterBirthDateField',
		'characterBirthPlaceField',
		'characterDeathDateField',
		'characterDeathPlaceField',
		'characterPortraitField',
		'characterPortraitImage',
		'characterStylesList',
		'characterStylesInput',
		'characterMastersList'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'private - class helpers' }
LogosCharacterView class >> noPortraitForm [
	"Answer the placeholder shown when a character has no portrait yet."
]

{ #category : 'actions' }
LogosCharacterView >> addCharacterStyle [
	"Add the typed style to the loaded character and refresh the list."

	character ifNil: [ ^ self ].
	characterStylesInput text notEmpty ifFalse: [ ^ self ].
	character addStyle: characterStylesInput text.
	characterStylesInput text: ''.
	self refreshCharacterStyles
]

{ #category : 'private' }
LogosCharacterView >> applyFieldsTo: aLogosCharacter [
	"Write every field text into aLogosCharacter scalars."

	aLogosCharacter name: characterNameField text.
	aLogosCharacter birthDate: characterBirthDateField text.
	aLogosCharacter birthPlace: characterBirthPlaceField text.
	aLogosCharacter deathDate: characterDeathDateField text.
	aLogosCharacter deathPlace: characterDeathPlaceField text.
	aLogosCharacter portraitUrl: characterPortraitField text
]

{ #category : 'accessing' }
LogosCharacterView >> character [

	^ character
]

{ #category : 'accessing' }
LogosCharacterView >> characterBirthDateField [

	^ characterBirthDateField
]

{ #category : 'accessing' }
LogosCharacterView >> characterBirthPlaceField [

	^ characterBirthPlaceField
]

{ #category : 'accessing' }
LogosCharacterView >> characterDeathDateField [

	^ characterDeathDateField
]

{ #category : 'accessing' }
LogosCharacterView >> characterDeathPlaceField [

	^ characterDeathPlaceField
]

{ #category : 'initialization' }
LogosCharacterView >> characterFieldsGrid [
	"Grid with the scalar character fields."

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

{ #category : 'private' }
LogosCharacterView >> characterFolder [
	"Folder where the loaded character lives in the save format, when the book is rooted and the character is stored; answer nil otherwise."

	(book isNil or: [ book rootFolder isNil or: [ character isNil ] ]) ifTrue: [ ^ nil ].
	^ book rootFolder / 'characters' / (LogosStore slugFor: character name)
]

{ #category : 'initialization' }
LogosCharacterView >> characterLayout [
	"Layout of the character page: passport row, fields, styles editor and known masters."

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
LogosCharacterView >> characterMastersList [

	^ characterMastersList
]

{ #category : 'accessing' }
LogosCharacterView >> characterNameField [

	^ characterNameField
]

{ #category : 'accessing' }
LogosCharacterView >> characterPortraitField [

	^ characterPortraitField
]

{ #category : 'accessing' }
LogosCharacterView >> characterPortraitImage [

	^ characterPortraitImage
]

{ #category : 'accessing' }
LogosCharacterView >> characterStylesInput [

	^ characterStylesInput
]

{ #category : 'accessing' }
LogosCharacterView >> characterStylesList [

	^ characterStylesList
]

{ #category : 'initialization' }
LogosCharacterView >> initializePresenters [
	"Instantiate the character fields, the styles editor, the masters list and the portrait."

	characterNameField := self instantiate: SpTextPresenter.
	characterBirthDateField := self instantiate: SpTextPresenter.
	characterBirthPlaceField := self instantiate: SpTextPresenter.
	characterDeathDateField := self instantiate: SpTextPresenter.
	characterDeathPlaceField := self instantiate: SpTextPresenter.
	characterPortraitField := self instantiate: SpTextPresenter.

	characterPortraitImage := self instantiate: SpImagePresenter.
	characterPortraitImage beAutoScale.

	characterStylesList := self newEasyTreeListView
		                       addStyle: 'stTree';
		                       roots: #(  );
		                       children: [ :eachItem | #(  ) ];
		                       display: [ :eachItem | eachItem asString ];
		                       whenSelectedItemChangedDo: [ :eachStyle | selectedStyle := eachStyle ];
		                       yourself.
	characterStylesInput := self instantiate: SpTextPresenter.
	characterMastersList := self newEasyTreeListView
		                        addStyle: 'stTree';
		                        roots: #(  );
		                        children: [ :eachItem | #(  ) ];
		                        display: [ :eachItem | eachItem displayName ];
		                        yourself.
	self layout: self characterLayout
]

{ #category : 'updating' }
LogosCharacterView >> loadCharacter: aLogosCharacter book: aLogosBook [
	"Load aLogosCharacter and its book, fill the fields and refresh the lists and the portrait."

	character := aLogosCharacter.
	book := aLogosBook.
	selectedStyle := nil.
	characterNameField text: character name.
	characterBirthDateField text: character birthDate.
	characterBirthPlaceField text: character birthPlace.
	characterDeathDateField text: character deathDate.
	characterDeathPlaceField text: character deathPlace.
	characterPortraitField text: character portraitUrl.
	self refreshCharacterPortrait.
	self refreshCharacterStyles.
	self refreshCharacterMasters
]

{ #category : 'private - widgets' }
LogosCharacterView >> newButtonLabeled: aString action: aBlock [

	^ (self instantiate: SpButtonPresenter)
		  label: aString;
		  action: aBlock;
		  yourself
]

{ #category : 'private - widgets' }
LogosCharacterView >> newLabelWithText: aString [

	^ (self instantiate: SpLabelPresenter) label: aString
]

{ #category : 'private' }
LogosCharacterView >> passportImageForForm: aForm [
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
LogosCharacterView >> refreshCharacterMasters [
	"Reload the known masters list with the loaded character masters."

	characterMastersList roots: (character ifNil: [ #(  ) ] ifNotNil: [ character knownMasters asArray ])
]

{ #category : 'updating' }
LogosCharacterView >> refreshCharacterPortrait [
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
LogosCharacterView >> refreshCharacterStyles [
	"Reload the styles list with the loaded character styles."

	characterStylesList roots: (character ifNil: [ #(  ) ] ifNotNil: [ character styles asArray ])
]

{ #category : 'actions' }
LogosCharacterView >> removeCharacterStyle: aString [
	"Remove the given style from the loaded character and refresh the list."

	character ifNil: [ ^ self ].
	character styles remove: aString ifAbsent: [ nil ].
	self refreshCharacterStyles
]

{ #category : 'actions' }
LogosCharacterView >> removeSelectedCharacterStyle [
	"Remove the style selected in the styles list."

	selectedStyle ifNil: [ ^ self ].
	self removeCharacterStyle: selectedStyle.
	selectedStyle := nil
]

{ #category : 'updating' }
LogosCharacterView >> reset [
	"Clear the loaded character and every field of the page."

	character := nil.
	book := nil.
	characterNameField text: ''.
	characterBirthDateField text: ''.
	characterBirthPlaceField text: ''.
	characterDeathDateField text: ''.
	characterDeathPlaceField text: ''.
	characterPortraitField text: ''.
	self refreshCharacterPortrait.
	self refreshCharacterStyles.
	self refreshCharacterMasters
]

{ #category : 'accessing' }
LogosCharacterView >> selectedStyle [

	^ selectedStyle
]
