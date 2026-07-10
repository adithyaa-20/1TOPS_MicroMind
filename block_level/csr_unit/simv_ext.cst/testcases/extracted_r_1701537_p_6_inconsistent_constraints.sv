class c_1701537_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701537_6;
    c_1701537_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000000z01xx1x01x0xxzzxx11zzx0z1zxzzzxxxxxzxxzzxzxxzxzxzzxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
