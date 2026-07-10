class c_1704306_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704306_6;
    c_1704306_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0x1z1z00z0zx1xxz0x01z1101xzz1xzzxxxxzzxzxzxxxxzxxzxxzzzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
