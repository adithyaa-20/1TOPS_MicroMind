class c_1704631_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704631_6;
    c_1704631_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0001z11xzx100z0010xx1xxx000xzzzxzzxxxzzzzxxxxzzzzxzxxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
