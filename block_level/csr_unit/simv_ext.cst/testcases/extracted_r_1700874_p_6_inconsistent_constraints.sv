class c_1700874_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700874_6;
    c_1700874_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zxx01zz10z0x1x1z1z0x10zxxzz1zxxxxzxxxxzzzzxxzxzxxxzxzxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
