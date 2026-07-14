class c_143_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_143_5;
    c_143_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x110zzxx1z0xz0zx1110xx111zz1xxzzxzzxxzzzxzxxxxzxzxzxxzxzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
