class c_1704333_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704333_6;
    c_1704333_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x01x110xxzzz10z0x0111z00xz011zxxzxzxzzxxzxxzzxxxzzxxxzxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
