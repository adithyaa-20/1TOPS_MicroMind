class c_1701545_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701545_6;
    c_1701545_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0100x010z1x1z1z01xzx10z1zzxz0z0zzzzxxxxxzxxxxzzxxxzxxzzxxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
