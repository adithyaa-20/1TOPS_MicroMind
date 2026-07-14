class c_240_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_240_6;
    c_240_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx111zxzzz1xxzzx100x1x10010x01zzzxxxxzxxxxxxxxzxzxxzxzxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
