#!/bin/bash

VERSION=`grep 'version=' VERSION | sed 's/version=//'`
LANGUAGES=(fr en pt es de it)

clean () {
  rm -r ${LANGUAGES[@]}
  rm *.tar.gz
}

archive () {
  for i in "${!LANGUAGES[@]}"
  do
    LANGUAGE=${LANGUAGES[$i]}
    cp -r i18n $LANGUAGE
    for j in "${!LANGUAGES[@]}"
    do
      if [ "${LANGUAGES[$j]}" != "$LANGUAGE" ]
      then
        find $LANGUAGE -name ${LANGUAGES[$j]}.json -exec rm '{}' \;
      fi
    done
    tar cfz $LANGUAGE-${VERSION}.tar.gz -C $LANGUAGE .
  done
}

publish () {
  case "$VERSION" in
    *SNAPSHOT) nexusRepository='snapshots' ;;
    *)         nexusRepository='releases' ;;
  esac
  for i in "${!LANGUAGES[@]}"
  do
    LANGUAGE=${LANGUAGES[$i]}
    mvn deploy:deploy-file -DgroupId=com.opendigitaleducation -DartifactId=ong-i18n -Dversion=$VERSION -Dpackaging=tar.gz -Dclassifier=$LANGUAGE -Dfile=$LANGUAGE-${VERSION}.tar.gz -DrepositoryId=ode-$nexusRepository -Durl=https://maven.opendigitaleducation.com/nexus/content/repositories/ode-$nexusRepository/
  done
}

for param in "$@"
do
  case $param in
    clean)
      clean
      ;;
    archive)
      archive
      ;;
    publish)
      publish
      ;;
    *)
      echo "Invalid argument : $param"
  esac
done

