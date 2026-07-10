class c_1704897_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704897_6;
    c_1704897_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xx0x01111z0x1xxzzx111z1xz1z0zxzzxzzxzzzzzzxzzxxxzxzxzzxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
