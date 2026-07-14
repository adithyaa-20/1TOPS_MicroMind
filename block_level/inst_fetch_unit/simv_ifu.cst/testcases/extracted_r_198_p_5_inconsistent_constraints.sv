class c_198_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_198_5;
    c_198_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz1z0x110xz0x1zzzx1x1x001z0x10zxzxzxzzzzzxxzzxzzxxzzzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
