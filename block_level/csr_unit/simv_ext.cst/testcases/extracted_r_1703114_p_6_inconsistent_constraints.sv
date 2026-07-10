class c_1703114_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703114_6;
    c_1703114_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx01x0zz0z0xx1z0z00zx0x101z0zxxxzxzzzzxxzxxzxxxxzxxxzzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
