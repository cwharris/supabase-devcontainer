#!/bin/bash
set -e

# Parse arguments
STOP_CONTAINERS=false
REMOVE_CONTAINERS=false
REMOVE_IMAGES=false
REMOVE_VOLUMES=false
while [[ $# -gt 0 ]]; do
    case $1 in
        --stop)
            STOP_CONTAINERS=true
            shift
            ;;
        --rm)
            REMOVE_CONTAINERS=true
            shift
            ;;
        --rmv)
            REMOVE_VOLUMES=true
            shift
            ;;
        --rmi)
            REMOVE_IMAGES=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--stop] [--rm] [--rmv] [--rmi]"
            exit 1
            ;;
    esac
done

if [ "$STOP_CONTAINERS" = true ]; then
    echo "Stopping all containers matching 'supabase-*'..."
    docker ps -a --filter "name=supabase-*" --format "{{.Names}}" | while read container; do
        if [ -n "$container" ]; then
            echo "  Stopping $container..."
            docker stop "$container" 2>/dev/null || true
        fi
    done
fi

if [ "$REMOVE_CONTAINERS" = true ]; then
    echo "Removing all containers matching 'supabase-*'..."
    docker ps -a --filter "name=supabase-*" --format "{{.Names}}" | while read container; do
        if [ -n "$container" ]; then
            echo "  Removing $container..."
            docker rm "$container" 2>/dev/null || true
        fi
    done
fi

if [ "$REMOVE_VOLUMES" = true ]; then
    echo "Removing all volumes matching 'supabase-*'..."
    docker volume ls --filter "name=supabase-*" --format "{{.Name}}" | while read volume; do
        if [ -n "$volume" ]; then
            echo "  Removing $volume..."
            docker volume rm "$volume" 2>/dev/null || true
        fi
    done
fi


if [ "$REMOVE_IMAGES" = true ]; then
    echo "Removing all images matching 'supabase/*'..."
    docker images --filter "reference=supabase/*" --format "{{.Repository}}:{{.Tag}}" | while read image; do
        if [ -n "$image" ]; then
            echo "  Removing $image..."
            docker rmi "$image" 2>/dev/null || true
        fi
    done
fi