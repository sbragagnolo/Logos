"
I am a labeled section of the LogosCastView easy tree: a group node ('Personajes' or 'Episodios') holding the book entities shown under it. I reuse the LogosTreeItem tree contract: activating me does nothing.
"
Class {
	#name : 'LogosCastSection',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'entities'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'instance creation' }
LogosCastSection class >> titled: aString entities: aCollectionOfLogosEntities [

	^ self new
		title: aString;
		entities: aCollectionOfLogosEntities;
		yourself

]

{ #category : 'accessing' }
LogosCastSection >> entities [

	^ entities

]

{ #category : 'accessing' }
LogosCastSection >> entities: aCollectionOfLogosEntities [
	entities := aCollectionOfLogosEntities

]

{ #category : 'initialization' }
LogosCastSection >> initialize [

	super initialize.
	entities := OrderedCollection new

]

{ #category : 'tree' }
LogosCastSection >> treeChildren [
	"The section children are the entities it holds."

	^ entities

]
