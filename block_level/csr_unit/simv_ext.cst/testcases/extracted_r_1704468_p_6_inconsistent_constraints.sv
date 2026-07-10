class c_1704468_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704468_6;
    c_1704468_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0z1zzx0xx0z00z0z1z1zxxzx1zxz0xxxxxxxxxxxzxzzxxxxxxxxxxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
