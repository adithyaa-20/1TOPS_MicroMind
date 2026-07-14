class c_200_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_200_6;
    c_200_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxxxz01x0x1zx0xx0zzxxxzz0x101zxxxxxxxzzxxxxzxzxzzzxzzxzxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
