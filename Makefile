deploy:
	rsync -avz --exclude '_build' --exclude 'deps' --exclude '.git' --exclude '.elixir_ls' . pi@10.0.0.8:~/bonbonbon/

run-local:
	mix run -e "KeypadPrinter.CLI.main()"

restart:
	ssh pi@10.0.0.8 'sudo systemctl restart bonbonbon'

deploy-full: deploy restart
