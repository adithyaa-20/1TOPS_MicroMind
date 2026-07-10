class c_1700866_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700866_6;
    c_1700866_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1xxx000z01010x11x100zx0zz1x00xxzzzzzzxzxxxxzzxzxxxxzzxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
