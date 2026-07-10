class c_1700214_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700214_6;
    c_1700214_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0x11z1z00xx1z101x01xzz1xz0z10xzzzzxxzxzxxzxxzzzxxxxzzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
