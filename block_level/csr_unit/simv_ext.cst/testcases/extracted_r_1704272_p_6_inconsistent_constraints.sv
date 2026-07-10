class c_1704272_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704272_6;
    c_1704272_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10z11z1x00z0z00zx0100100xx11z1xxzxxxzzxzxxxxzxxxzxxzxzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
