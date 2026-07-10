class c_1704470_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704470_6;
    c_1704470_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0xz00z00zzx0x1100x0x0x001xxz1xzzzxxxxxxxxxxzxzxxxxzxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
