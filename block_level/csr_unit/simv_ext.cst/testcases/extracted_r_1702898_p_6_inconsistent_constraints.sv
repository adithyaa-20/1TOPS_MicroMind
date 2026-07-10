class c_1702898_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702898_6;
    c_1702898_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0xzx1111xx1000001x111x10xzxz0zxzxzzzxxxzzxzxzzzzxxzzzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
