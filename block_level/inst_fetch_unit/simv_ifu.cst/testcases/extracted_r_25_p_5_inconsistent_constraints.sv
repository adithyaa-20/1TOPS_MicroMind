class c_25_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_25_5;
    c_25_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zx10x0z1z1zz1010010011z0x1z1xxxxxxzxxxxxzxzzxzxxzzxzzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
