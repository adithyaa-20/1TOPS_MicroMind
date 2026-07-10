class c_1702209_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702209_6;
    c_1702209_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100101z1xx0z00zz0z1zx1z110xx1x1zzxxzzzzxxzxxxxxxxzzxzxxxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
