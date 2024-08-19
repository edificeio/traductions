#!/bin/bash

VERSION=`grep 'version=' VERSION | sed 's/version=//'`
LANGUAGES=(fr en pt es de it co)
GROUPID=opendigitaleducation
NAME=ong-i18n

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
  tar cfz all-${VERSION}.tar.gz ./i18n conf.j2
}

publish () {
  case "$VERSION" in
    *SNAPSHOT) nexusRepository='snapshots' ;;
    *)         nexusRepository='releases' ;;
  esac
#  for i in "${!LANGUAGES[@]}"
#  do
#    LANGUAGE=${LANGUAGES[$i]}
    docker run --rm -v "$(echo ~/.m2)":/root/.m2 -v "$(pwd)":/usr/src/mymaven -w /usr/src/mymaven maven:3.3-jdk-8 mvn deploy:deploy-file -DgroupId=com.opendigitaleducation -DartifactId=ong-i18n -Dversion=$VERSION -Dpackaging=tar.gz -Dclassifier=fr -Dfile=fr-${VERSION}.tar.gz -Dfiles=en-${VERSION}.tar.gz,pt-${VERSION}.tar.gz,es-${VERSION}.tar.gz,de-${VERSION}.tar.gz,it-${VERSION}.tar.gz,co-${VERSION}.tar.gz,all-${VERSION}.tar.gz,all-${VERSION}.tar.gz -Dclassifiers=en,pt,es,de,it,co,all, -Dtypes=tar.gz,tar.gz,tar.gz,tar.gz,tar.gz,tar.gz,tar.gz,tar.gz -DrepositoryId=ode-$nexusRepository -Durl=https://maven.opendigitaleducation.com/nexus/content/repositories/ode-$nexusRepository/
#  done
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

