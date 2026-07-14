class c_422_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_422_5;
    c_422_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx10zx101x00zzx1zz0x111011xz10xzxxzzxxxxzzzxzxzzxxxzzzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
