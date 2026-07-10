class c_1702584_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702584_6;
    c_1702584_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xz1z1xz100xz0z00z10xzxxz1z001zxzxxzzxxzxxzxxxzzzxzzxzxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
