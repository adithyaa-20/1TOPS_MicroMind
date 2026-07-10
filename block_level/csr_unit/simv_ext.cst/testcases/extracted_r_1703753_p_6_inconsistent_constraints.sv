class c_1703753_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703753_6;
    c_1703753_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzz1xz0111x01x101xz0z01xx0z1xzzxxxxxxzxzxzzxxxxzzzzzxxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
