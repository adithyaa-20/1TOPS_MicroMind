class c_1704050_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704050_6;
    c_1704050_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzx0z1xxz001100x0z1xxx00x101zz0zzxzxxxzxxzzzzxxzzzzzzzxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
