class c_1704554_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704554_6;
    c_1704554_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z111010z0z1xzzzzx011z00x0xz1xzxzxxzzxzxzxxzxzxzzxxzxxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
