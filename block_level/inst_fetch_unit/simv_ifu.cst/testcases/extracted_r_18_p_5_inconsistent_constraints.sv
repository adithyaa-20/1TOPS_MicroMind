class c_18_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_18_5;
    c_18_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzxzxzzz1x0zzzz0x10x0zzzx0z10zzxxxxzxxxxxxxxzxzzzxxxzxxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
