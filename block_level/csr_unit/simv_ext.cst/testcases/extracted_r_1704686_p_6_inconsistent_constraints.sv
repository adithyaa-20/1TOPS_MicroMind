class c_1704686_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704686_6;
    c_1704686_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx10z0z0010x1z0xz1xx00xxx000xxxxxxxzzxxxzzzzxzzxzxxxzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
