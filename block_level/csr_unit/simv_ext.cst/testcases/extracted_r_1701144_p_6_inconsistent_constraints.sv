class c_1701144_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701144_6;
    c_1701144_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1x00zz1xx00z00zx0z111xzzx0x11zzxzxxzxzxzxxxxzxxxzxzzzxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
