class c_302_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_302_5;
    c_302_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x000x1zx1x10zxz1z0x1x00x1zzz1001zxzzzzzxxxxzzzzzzzxzxxxxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
