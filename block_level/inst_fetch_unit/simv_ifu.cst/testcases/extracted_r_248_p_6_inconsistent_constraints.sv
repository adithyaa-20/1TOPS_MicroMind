class c_248_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_248_6;
    c_248_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z01z1x101zxz0110x01xx0x0z0zzz0xxzxzxxzxzzzxxxxzzzxzzzxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
