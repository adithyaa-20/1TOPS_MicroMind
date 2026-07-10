class c_1704022_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704022_6;
    c_1704022_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z1z010z1x1100z010000x00x111z1xxxzzzxxxzxxxxzzxzxzzxxzxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
