class c_414_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_414_5;
    c_414_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x01x0z01z110000zzz00zx00xzz1xzzxxxxzzzzzxxxzxzxzxzxxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
