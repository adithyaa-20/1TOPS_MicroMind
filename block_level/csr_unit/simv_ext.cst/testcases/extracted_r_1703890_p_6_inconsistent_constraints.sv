class c_1703890_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703890_6;
    c_1703890_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x101x1xx0x10z10zz1x0zz0x0z101z0zzxxzzzxxzxxxxxxzzxzxxxzzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
