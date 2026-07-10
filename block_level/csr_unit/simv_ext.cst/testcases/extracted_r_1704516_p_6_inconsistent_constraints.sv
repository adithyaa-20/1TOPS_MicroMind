class c_1704516_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704516_6;
    c_1704516_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zx1x1101z0011zzz1zxz00x0z0z1zxxzxxxzzxxxxxxxxzxxxzzzxxzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
