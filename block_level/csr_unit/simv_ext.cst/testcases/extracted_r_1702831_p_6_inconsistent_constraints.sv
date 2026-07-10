class c_1702831_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702831_6;
    c_1702831_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xz1x0101001xz10z1xxz0011z0101xzzzxxzxzxxzzzzxxzzzzxxxxxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
