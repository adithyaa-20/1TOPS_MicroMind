class c_1702635_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702635_6;
    c_1702635_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0101011xz1xx0zxz11x0z1x1zz00z1xzxzzxxzxxxzzzxzxzxzzxxxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
