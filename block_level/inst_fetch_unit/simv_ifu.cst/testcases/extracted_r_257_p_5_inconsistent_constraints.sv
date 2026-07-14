class c_257_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_257_5;
    c_257_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zxx1x11z1zzx1z1zz11x0x1x00x0zxzzzzzxxzzzxzxxzzzzxzzzzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
