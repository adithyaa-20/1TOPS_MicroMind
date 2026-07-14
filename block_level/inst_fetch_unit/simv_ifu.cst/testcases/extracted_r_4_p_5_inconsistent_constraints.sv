class c_4_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_4_5;
    c_4_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011zzz1zz10xz0zx01zxz1x0x00x0x0zzxxxzxxxzxzzzxxxzzzxzxxzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
