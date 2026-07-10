class c_1700589_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700589_6;
    c_1700589_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10100010xzx011z110z0z0zx0000x0xxxxzzxxzxxzxzzxxzzzxxzzzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
