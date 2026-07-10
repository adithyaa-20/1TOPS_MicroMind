class c_1704918_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704918_6;
    c_1704918_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zxzxxx10xzx0xxxzx1xz1xx0zzzzzzxxxzzzzzzzzxxxzzxzxxzzxzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
