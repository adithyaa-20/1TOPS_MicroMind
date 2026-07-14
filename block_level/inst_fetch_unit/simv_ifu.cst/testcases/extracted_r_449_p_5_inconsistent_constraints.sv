class c_449_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_449_5;
    c_449_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx00x0xzxzxz1xzxz0xzzxx1x100zxzxzxxzxxzzxxxxzzxxzzzzxxxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
