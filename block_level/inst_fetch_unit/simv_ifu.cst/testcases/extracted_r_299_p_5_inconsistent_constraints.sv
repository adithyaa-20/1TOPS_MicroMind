class c_299_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_299_5;
    c_299_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0101111x111100001xxx0z0xzx00x1z0zzxxzxxzzzxzzzxxxzzzzzzzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
