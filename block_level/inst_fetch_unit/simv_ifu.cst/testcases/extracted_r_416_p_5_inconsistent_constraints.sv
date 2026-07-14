class c_416_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_416_5;
    c_416_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z111zzz01z11x0x0z01xz01x0zz1zxxxzzzxzzzzxxxxzzxzzxxzxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
