"
Row of quick book commands (open, save, save in and export) rendered as compact buttons. The host panel supplies the action block of every button; the view only owns the row, its labels and its styles.
"
Class {
	#name : 'LogosBookMenuView',
	#superclass : 'SpPresenter',
	#instVars : [
		'commands',
		'buttons'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'accessing' }
LogosBookMenuView >> buttons [

	^ buttons
]

{ #category : 'accessing' }
LogosBookMenuView >> commands: anArrayOfAssociations [
	"Install the label and action pairs of the row and rebuild the buttons."

	commands := anArrayOfAssociations.
	self rebuildButtons
]

{ #category : 'private' }
LogosBookMenuView >> compactButtonLabeled: aText action: aBlock [

	| newButton |
	newButton := (self instantiate: SpButtonPresenter)
		             label: aText;
		             action: aBlock;
		             yourself.
	newButton addStyle: 'compact'.
	^ newButton
]

{ #category : 'initialization' }
LogosBookMenuView >> initializePresenters [
	"Prepare the command buttons holder; the buttons appear when commands: is set."

	buttons := #(  ).
	self layout: (SpBoxLayout newLeftToRight
			 spacing: 4;
			 yourself)
]

{ #category : 'private' }
LogosBookMenuView >> rebuildButtons [
	"Instantiate a compact button per command pair and refresh the row layout."

	| newLayout |
	buttons := commands collect: [ :eachCommand | self compactButtonLabeled: eachCommand key action: eachCommand value ].
	newLayout := SpBoxLayout newLeftToRight
		             spacing: 4;
		             yourself.
	buttons do: [ :eachButton | newLayout add: eachButton ].
	self layout: newLayout
]
