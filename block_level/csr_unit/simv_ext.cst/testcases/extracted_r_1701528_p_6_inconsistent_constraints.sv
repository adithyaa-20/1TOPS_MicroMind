class c_1701528_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701528_6;
    c_1701528_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx10z0x0xxx01x0xxzxx01z00x0z01zzzzzxzxxxxxxzzzzxxxzxzxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
