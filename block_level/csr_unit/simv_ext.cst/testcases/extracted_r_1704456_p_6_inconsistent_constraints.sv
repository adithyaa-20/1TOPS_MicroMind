class c_1704456_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704456_6;
    c_1704456_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0x11z0x11xxx01zz0zz11z01x1zx1xxxxzzzzzzxzxxxxxzxxxxxzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
