class c_1700179_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700179_6;
    c_1700179_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0zz1x01xzz1z1zz11z0x0x01xx01x0xxxxzzzzxzzzzzzzzxxzxxxzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
