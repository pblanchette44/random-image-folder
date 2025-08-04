# random-image-folder

An ios app that gets images from the following endpoint
https://picsum.photos/v2/list

## Setup

Just open the project in xcode, there's no SPM dependencies, ios target is 18.5

## How to use

The app is divided in two screens, remote and local

the Remote tab peforms an async call to fetch the images from the remote source 
and the Local tab will fetch the data that is being stored locally.

You can swipe each cells in both views to access their related cache operation (save and delete respectively).

## Project structure

This is fairly standard View/ViewModel with an injected Service that is exposed via Swift protocols.

The imageService contains multiple implementations for both the local and remote views, and is configured with different ImageRepository since the data source 
changes based off the view.

## Things to improve.

Currently the remote page is relying on swiftUI's AsyncImage for simplcity, but that is bound to change in the future
to support a more localised loading state when saving to cache.

Also AsyncImage doesn't support caching directly, it was a bit of a bad design choice from my part from the start.

In a future rework I'd like to have a in memory caching to avoid reloading the view everytime the user switches tabs.


