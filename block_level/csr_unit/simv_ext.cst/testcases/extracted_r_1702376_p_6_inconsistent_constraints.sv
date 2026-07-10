class c_1702376_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702376_6;
    c_1702376_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zz010x1z1z01xzz0zzzxxzxzxz0x00xxzzxzxxzzxxxxzxzxzzzzxxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
