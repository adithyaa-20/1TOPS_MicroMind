class c_52_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_52_6;
    c_52_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxzxz01zz010z1zz00x0z11001zx01xzzxzxzzzxxzzzzzzzzxxxxzxxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
