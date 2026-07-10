class c_1704615_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704615_6;
    c_1704615_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1011010xxx1x01zz0x1zx1zz1xx0z1x1xxzzzzxzxzzxxzxzxzzzxxzxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
