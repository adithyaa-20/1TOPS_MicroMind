class c_68_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_68_5;
    c_68_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z10xzz10xx000x10xxx00x0011x0xzzxxzxzxxzxzzzxxzzzxzxzxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
